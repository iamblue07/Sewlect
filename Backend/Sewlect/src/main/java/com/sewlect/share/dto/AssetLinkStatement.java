package com.sewlect.share.dto;

import com.fasterxml.jackson.annotation.JsonProperty;

import java.util.List;

public record AssetLinkStatement(
        List<String> relation,
        Target target
) {

    public record Target(
            String namespace,
            @JsonProperty("package_name") String packageName,
            @JsonProperty("sha256_cert_fingerprints") List<String> sha256CertFingerprints
    ) {
    }
}
