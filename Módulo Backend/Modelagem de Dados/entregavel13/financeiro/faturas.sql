-- Execute com psql em um banco de testes.
CREATE TABLE IF NOT EXISTS faturas (
    id INTEGER PRIMARY KEY,
    cliente TEXT NOT NULL,
    valor NUMERIC(12, 2) NOT NULL CHECK (valor > 0)
);

BEGIN;
INSERT INTO faturas (id, cliente, valor) VALUES
    (1, 'Ana', 150.00),
    (2, 'Bruno', 250.00)
ON CONFLICT (id) DO NOTHING;
COMMIT;

SELECT SUM(valor) AS total_faturado FROM faturas;
