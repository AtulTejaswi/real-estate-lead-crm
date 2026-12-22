package com.example.crm.shared.web;

import org.springframework.http.HttpStatus;

/**
 * Use for expected API failures (400, 401, 403, 404, 409, 412, 422, 429). The message becomes the
 * Problem Details {@code detail}; {@code code} is the stable machine-readable code.
 */
public class ApiException extends RuntimeException {

    private final HttpStatus status;
    private final String code;

    public ApiException(HttpStatus status, String code, String detail) {
        super(detail);
        this.status = status;
        this.code = code;
    }

    public HttpStatus getStatus() {
        return status;
    }

    public String getCode() {
        return code;
    }
}
