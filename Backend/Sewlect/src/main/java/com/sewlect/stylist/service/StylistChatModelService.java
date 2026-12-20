package com.sewlect.stylist.service;

import com.openai.errors.OpenAIException;
import com.sewlect.common.ai.config.DeepInfraConfig;
import com.sewlect.common.ai.service.AiModelSelection;
import com.sewlect.common.ai.service.ContentSafetyService;
import com.sewlect.common.ai.service.LanguageDetectionService;
import com.sewlect.common.exception.ExternalServiceException;
import com.sewlect.common.logging.enums.ExternalCallOutcome;
import com.sewlect.common.logging.support.ExternalCallLogger;
import com.sewlect.common.retry.support.Retries;
import com.sewlect.stylist.domain.AssistantTurn;
import com.sewlect.stylist.domain.StylistPromptContext;
import com.sewlect.stylist.entity.StylistMessage;
import com.sewlect.stylist.enums.AssistantTurnState;
import com.sewlect.stylist.enums.MessageRole;
import com.sewlect.stylist.properties.StylistChatProperties;
import com.sewlect.stylist.properties.StylistGuardrailProperties;
import com.sewlect.stylist.support.StylistSystemPromptComposer;
import com.sewlect.stylist.support.StylistTurnRenderer;
import com.sewlect.stylist.support.StylistTurnValidator;
import lombok.AllArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.jspecify.annotations.Nullable;
import org.springframework.ai.chat.client.ChatClient;
import org.springframework.ai.chat.messages.AssistantMessage;
import org.springframework.ai.chat.messages.Message;
import org.springframework.ai.chat.messages.SystemMessage;
import org.springframework.ai.chat.messages.UserMessage;
import org.springframework.ai.openai.OpenAiChatModel;
import org.springframework.ai.openai.OpenAiChatOptions;
import org.springframework.boot.context.properties.EnableConfigurationProperties;
import org.springframework.stereotype.Service;

import java.time.Duration;
import java.util.ArrayList;
import java.util.List;
import java.util.Locale;
import java.util.Optional;
import java.util.UUID;

@Slf4j
@Service
@AllArgsConstructor
@EnableConfigurationProperties(StylistChatProperties.class)
public class StylistChatModelService {

    private static final String OPERATION_TURN = "stylist-turn";
    private static final String PROPOSAL_REQUEST_CONTEXT = "Please propose outfits for me.";

    private final OpenAiChatModel chatModel;
    private final StylistSystemPromptComposer systemPromptComposer;
    private final StylistTurnValidator turnValidator;
    private final StylistTurnRenderer turnRenderer;
    private final ContentSafetyService contentSafetyService;
    private final ExternalCallLogger externalCallLogger;
    private final StylistGuardrailProperties guardrailProperties;
    private final LanguageDetectionService languageDetectionService;
    private final AiModelSelection aiModelSelection;
    private final StylistChatProperties chatProperties;

    public AssistantTurn nextTurn(StylistPromptContext context, List<StylistMessage> history,
                                  String newUserContentOrNull, boolean proposalRequested) {
        String canary = newCanary();
        Locale expectedLanguage = expectedLanguage(history, newUserContentOrNull);
        List<Message> messages = buildMessages(context, history, newUserContentOrNull, proposalRequested, canary,
                expectedLanguage);
        String userContext = newUserContentOrNull != null ? newUserContentOrNull : lastUserContent(history);

        RejectedAnswers rejected = new RejectedAnswers();
        try {
            return Retries.call(chatProperties.maxAttempts() - 1,
                    UnusableAnswer.class::isInstance,
                    (failure, retry) -> Duration.ZERO,
                    () -> accepted(attempt(messages, canary, userContext, expectedLanguage), rejected));
        } catch (UnusableAnswer noneAccepted) {
            return bestOf(rejected, userContext, expectedLanguage);
        }
    }

    private AssistantTurn accepted(Attempt attempt, RejectedAnswers rejected) {
        switch (attempt) {
            case Attempt.Accepted accepted -> {
                return accepted.turn();
            }
            case Attempt.WrongLanguage wrongLanguage -> rejected.wrongLanguageTurn = wrongLanguage.turn();
            case Attempt.Fallback fallback -> rejected.fallbackReplies.addFirst(fallback.reply());
            case Attempt.Blocked _ -> rejected.blocked = true;
            case Attempt.Rejected _ -> {
            }
        }
        throw new UnusableAnswer();
    }

    private AssistantTurn bestOf(RejectedAnswers rejected, String userContext, @Nullable Locale expectedLanguage) {
        boolean blocked = rejected.blocked;
        if (rejected.wrongLanguageTurn != null) {
            if (isSafe(userContext, rejected.wrongLanguageTurn)) {
                log.warn("Stylist turn kept answering outside the expected language {}; accepting it rather than refusing",
                        expectedLanguage);
                return rejected.wrongLanguageTurn;
            }
            blocked = true;
        }

        return fallbackTurn(userContext, rejected.fallbackReplies, blocked, expectedLanguage);
    }

    private AssistantTurn fallbackTurn(String userContext, List<String> fallbackReplies, boolean blocked,
                                       @Nullable Locale expectedLanguage) {
        for (String reply : fallbackReplies) {
            if (contentSafetyService.checkAssistantReply(userContext, reply).safe()) {
                return AssistantTurn.withoutProposal(AssistantTurnState.CLARIFYING, reply);
            }
        }
        if (blocked || !fallbackReplies.isEmpty()) {
            return AssistantTurn.withoutProposal(AssistantTurnState.DECLINED, guardrailProperties.refusalMessage(expectedLanguage));
        }
        throw new ExternalServiceException("DeepInfra stylist turn returned no usable reply");
    }

    private List<Message> buildMessages(StylistPromptContext context, List<StylistMessage> history,
                                        String newUserContentOrNull, boolean proposalRequested, String canary,
                                        @Nullable Locale expectedLanguage) {
        List<Message> messages = new ArrayList<>();
        messages.add(new SystemMessage(systemPromptComposer.compose(context, proposalRequested, canary)));
        for (StylistMessage message : history) {
            messages.add(message.getRole() == MessageRole.USER
                    ? new UserMessage(message.getContent())
                    : new AssistantMessage(turnRenderer.renderHistoryMessage(message)));
        }
        if (newUserContentOrNull != null) {
            messages.add(new UserMessage(newUserContentOrNull));
        }
        if (expectedLanguage != null) {
            messages.add(new SystemMessage(languageNote(expectedLanguage)));
        }
        return messages;
    }

    private Attempt attempt(List<Message> messages, String canary, String userContext,
                            @Nullable Locale expectedLanguage) {
        long startedAt = System.nanoTime();
        AssistantTurn turn;
        try {
            turn = ChatClient.create(chatModel).prompt()
                    .options(OpenAiChatOptions.builder().model(aiModelSelection.chatModel()))
                    .messages(messages)
                    .call()
                    .entity(AssistantTurn.class);
        } catch (RuntimeException e) {
            if (isTransportFailure(e)) {
                logTurn(startedAt, ExternalCallOutcome.PERMANENT_FAILURE);
                throw new ExternalServiceException("DeepInfra stylist turn failed: " + e.getMessage());
            }
            logTurn(startedAt, ExternalCallOutcome.RETRYABLE_FAILURE);
            return new Attempt.Rejected();
        }

        if (turnValidator.leaksCanary(turn, canary)) {
            logTurn(startedAt, ExternalCallOutcome.RETRYABLE_FAILURE);
            return new Attempt.Blocked();
        }

        if (!turnValidator.isValid(turn)) {
            logTurn(startedAt, ExternalCallOutcome.RETRYABLE_FAILURE);
            String reply = turnValidator.usableReply(turn);
            return reply == null ? new Attempt.Rejected() : new Attempt.Fallback(reply);
        }

        logTurn(startedAt, ExternalCallOutcome.SUCCESS);
        AssistantTurn normalized = turnValidator.normalize(turn);
        if (turnValidator.isWrongLanguage(normalized, expectedLanguage)) {
            return new Attempt.WrongLanguage(normalized);
        }
        if (!isSafe(userContext, normalized)) {
            return new Attempt.Blocked();
        }
        return new Attempt.Accepted(normalized);
    }

    private boolean isSafe(String userContext, AssistantTurn turn) {
        return contentSafetyService.checkAssistantReply(userContext, turnRenderer.renderForSafetyCheck(turn)).safe();
    }

    private @Nullable Locale expectedLanguage(List<StylistMessage> history, @Nullable String newUserContentOrNull) {
        String latest = newUserContentOrNull != null ? newUserContentOrNull : lastUserContentOrNull(history);
        Optional<Locale> fromLatest = languageDetectionService.detect(latest);
        if (fromLatest.isPresent()) {
            return fromLatest.get();
        }
        List<String> userMessages = new ArrayList<>(history.stream()
                .filter(message -> message.getRole() == MessageRole.USER)
                .map(StylistMessage::getContent)
                .toList());
        if (newUserContentOrNull != null) {
            userMessages.add(newUserContentOrNull);
        }
        return languageDetectionService.detect(String.join("\n", userMessages)).orElse(null);
    }

    private String languageNote(Locale language) {
        String name = language.getDisplayLanguage(Locale.ENGLISH);
        return "The user writes in " + name + ". Write reply, title and summary in " + name
                + ". Write the search prompt in English.";
    }

    private String lastUserContent(List<StylistMessage> history) {
        String last = lastUserContentOrNull(history);
        return last != null ? last : PROPOSAL_REQUEST_CONTEXT;
    }

    private @Nullable String lastUserContentOrNull(List<StylistMessage> history) {
        for (int i = history.size() - 1; i >= 0; i--) {
            if (history.get(i).getRole() == MessageRole.USER) {
                return history.get(i).getContent();
            }
        }
        return null;
    }

    private String newCanary() {
        return "SWL-" + UUID.randomUUID().toString().replace("-", "").substring(0, 12).toUpperCase(Locale.ROOT);
    }

    private void logTurn(long startedAt, ExternalCallOutcome outcome) {
        externalCallLogger.logCall(DeepInfraConfig.PROVIDER, OPERATION_TURN,
                ExternalCallLogger.elapsedMillisSince(startedAt), outcome);
    }

    private boolean isTransportFailure(Throwable failure) {
        for (Throwable cause = failure; cause != null; cause = cause.getCause()) {
            if (cause instanceof OpenAIException) {
                return true;
            }
        }
        return false;
    }

    private static final class RejectedAnswers {

        private final List<String> fallbackReplies = new ArrayList<>();
        private boolean blocked;
        private @Nullable AssistantTurn wrongLanguageTurn;
    }

    private static final class UnusableAnswer extends RuntimeException {

        private UnusableAnswer() {
            super(null, null, false, false);
        }
    }

    private sealed interface Attempt {

        record Accepted(AssistantTurn turn) implements Attempt {
        }

        record Fallback(String reply) implements Attempt {
        }

        record Blocked() implements Attempt {
        }

        record Rejected() implements Attempt {
        }

        record WrongLanguage(AssistantTurn turn) implements Attempt {
        }
    }
}
