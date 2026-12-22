package com.example.crm.shared.audit;

/** Port implemented by the audit module; modules call this inside their own transaction. */
public interface AuditEventWriter {

    void write(AuditEvent event);
}
