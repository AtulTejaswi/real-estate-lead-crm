package com.example.crm.shared.security;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.util.UUID;
import javax.sql.DataSource;
import org.springframework.jdbc.datasource.DataSourceTransactionManager;
import org.springframework.jdbc.datasource.DataSourceUtils;
import org.springframework.transaction.TransactionDefinition;

public class TenantTransactionManager extends DataSourceTransactionManager {

    private static final ThreadLocal<UUID> CURRENT_ORG = new ThreadLocal<>();

    public TenantTransactionManager(DataSource dataSource) {
        super(dataSource);
    }

    public static void setCurrentOrganization(UUID orgId) {
        CURRENT_ORG.set(orgId);
    }

    public static UUID getCurrentOrganization() {
        return CURRENT_ORG.get();
    }

    public static void clearCurrentOrganization() {
        CURRENT_ORG.remove();
    }

    @Override
    protected void doBegin(Object transaction, TransactionDefinition definition) {
        super.doBegin(transaction, definition);
        UUID orgId = CURRENT_ORG.get();
        if (orgId != null) {
            Connection connection = DataSourceUtils.getConnection(getDataSource());
            try (PreparedStatement statement =
                    connection.prepareStatement("SELECT set_config('app.organization_id', ?, true)")) {
                statement.setString(1, orgId.toString());
                statement.execute();
            } catch (Exception e) {
                throw new RuntimeException("Failed to set tenant context", e);
            } finally {
                DataSourceUtils.releaseConnection(connection, getDataSource());
            }
        }
    }
}
