-- Execute em um banco de testes separado. O exemplo rejeita o débito de 150,00.
CREATE TABLE IF NOT EXISTS contas_clientes (
    id INTEGER PRIMARY KEY,
    saldo NUMERIC(12, 2) NOT NULL CHECK (saldo >= 0)
);
INSERT INTO contas_clientes (id, saldo) VALUES (1, 100.00)
ON CONFLICT (id) DO NOTHING;

BEGIN;
DO $$
BEGIN
    UPDATE contas_clientes
    SET saldo = saldo - 150.00
    WHERE id = 1 AND saldo >= 150.00;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Conta inexistente ou saldo insuficiente';
    END IF;
END $$;
-- Após a exceção, o PostgreSQL aborta a transação e COMMIT faz ROLLBACK.
COMMIT;
SELECT id, saldo FROM contas_clientes WHERE id = 1;
