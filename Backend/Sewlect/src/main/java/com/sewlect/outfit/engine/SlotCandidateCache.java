package com.sewlect.outfit.engine;

import com.sewlect.catalog.entity.Product;
import com.sewlect.outfit.rules.SlotConstraints;

import java.util.Arrays;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.UUID;

final class SlotCandidateCache {

    private final CompatibleSlotSearch slotSearch;
    private final AssemblyRequest request;
    private final BatchVariety variety;
    private final int limit;
    private final int refreshBelow;
    private final Map<Key, Fetch> fetches = new HashMap<>();

    SlotCandidateCache(CompatibleSlotSearch slotSearch, AssemblyRequest request, BatchVariety variety, int limit,
                       int topK) {
        this.slotSearch = slotSearch;
        this.request = request;
        this.variety = variety;
        this.limit = limit;
        this.refreshBelow = Math.max(topK, (limit + 1) / 2);
    }

    List<Product> find(SlotConstraints constraints, List<Product> chosen, float[] reference) {
        Key key = new Key(constraints, chosen.stream().map(Product::getId).toList(), Arrays.hashCode(reference));
        Fetch cached = fetches.get(key);
        if (cached != null) {
            List<Product> available = cached.available(variety);
            if (cached.unavailableAtFetch() == variety.unavailable().size() || available.size() >= refreshBelow) {
                return available;
            }
        }
        int unavailableAtFetch = variety.unavailable().size();
        List<Product> fetched = slotSearch.find(constraints, request.genders(), request.priceCeiling(), null,
                reference, Set.copyOf(variety.unavailable()), limit);
        Fetch fetch = new Fetch(fetched, unavailableAtFetch);
        fetches.put(key, fetch);
        return fetch.available(variety);
    }

    private record Key(SlotConstraints constraints, List<UUID> chosenIds, int referenceHash) {
    }

    private record Fetch(List<Product> candidates, int unavailableAtFetch) {

        List<Product> available(BatchVariety variety) {
            return candidates.stream().filter(candidate -> variety.available(candidate.getId())).toList();
        }
    }
}
