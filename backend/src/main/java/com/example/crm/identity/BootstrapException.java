package com.example.crm.identity;

/** Expected failure of the first-admin bootstrap command; the message is safe to print. */
public class BootstrapException extends RuntimeException {

    public BootstrapException(String message) {
        super(message);
    }
}
