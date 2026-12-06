-- GET /query/portfolio/by-user/{userId} filters portfolio_view by user_id and GET /query/transaction/by-portfolio/{portfolioId}
-- filters transaction_view by portfolio_id; neither column had an index, so every call scanned the whole table. Same indexes
-- as @Table(indexes) on PortfolioView and TransactionView (local ddl-auto=update).
-- Conditional because a database Hibernate already updated (local profile) and then baselined at V1 already has them;
-- MySQL 5.7 has no CREATE INDEX IF NOT EXISTS.
SET @idx_exists := (SELECT COUNT(*) FROM information_schema.statistics
                    WHERE table_schema = DATABASE() AND table_name = 'portfolio_view'
                      AND index_name = 'idx_portfolio_view_user_id');
SET @ddl := IF(@idx_exists = 0,
               'CREATE INDEX `idx_portfolio_view_user_id` ON `portfolio_view` (`user_id`)',
               'DO 0');
PREPARE stmt FROM @ddl;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

SET @idx_exists := (SELECT COUNT(*) FROM information_schema.statistics
                    WHERE table_schema = DATABASE() AND table_name = 'transaction_view'
                      AND index_name = 'idx_transaction_view_portfolio_id');
SET @ddl := IF(@idx_exists = 0,
               'CREATE INDEX `idx_transaction_view_portfolio_id` ON `transaction_view` (`portfolio_id`)',
               'DO 0');
PREPARE stmt FROM @ddl;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;
