package com.sewlect.common.exception;

import org.springframework.http.HttpStatus;

import java.util.UUID;

public class ResourceNotFoundException extends AppException {

    public ResourceNotFoundException(String message) {
        super(message, HttpStatus.NOT_FOUND);
    }

    public static ResourceNotFoundException product(UUID productId) {
        return new ResourceNotFoundException("Product not found: " + productId);
    }

    public static ResourceNotFoundException outfit(UUID outfitId) {
        return new ResourceNotFoundException("Outfit not found: " + outfitId);
    }

    public static ResourceNotFoundException user(UUID userId) {
        return new ResourceNotFoundException("User not found: " + userId);
    }

    public static ResourceNotFoundException userProfile(UUID userId) {
        return new ResourceNotFoundException("User profile not found: " + userId);
    }

    public static ResourceNotFoundException conversation(UUID conversationId) {
        return new ResourceNotFoundException("Conversation not found: " + conversationId);
    }
}
