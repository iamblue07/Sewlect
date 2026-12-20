package com.sewlect.outfit.service;

import com.sewlect.outfit.dto.OutfitResponse;
import com.sewlect.outfit.support.OutfitResponseAssembler;
import lombok.AllArgsConstructor;
import org.springframework.stereotype.Service;

import java.util.UUID;

@Service
@AllArgsConstructor
public class OutfitLookupService {

    private final OutfitItemQueryService outfitItemQueryService;
    private final OutfitResponseAssembler outfitResponseAssembler;

    public OutfitResponse getById(UUID outfitId, UUID userId) {
        return outfitResponseAssembler.toResponse(outfitItemQueryService.getById(outfitId), userId);
    }
}
