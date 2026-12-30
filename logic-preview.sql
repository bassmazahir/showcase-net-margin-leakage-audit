-- Core Audit Logic (Read-Only Excerpt)
-- Selected DuckDB SQL excerpt illustrating duplicate suppression and order-level
-- contribution reconciliation. Upstream ingestion, key normalization, period-cutoff
-- rules, and threshold parameters are maintained outside this repository.

WITH deduped_invoices AS (
    SELECT
        invoice_id,
        line_number,
        order_id,
        sku,
        gross_revenue_eur,
        standard_cost_eur
    FROM {{ stage_erp_lines }}
    QUALIFY ROW_NUMBER() OVER (
        PARTITION BY invoice_id, line_number, sku, gross_revenue_eur
        ORDER BY {{ ingest_watermark }} DESC
    ) = 1
),
reconciled_orders AS (
    SELECT
        d.order_id,
        SUM(d.gross_revenue_eur - d.standard_cost_eur) AS naive_margin_eur,
        COALESCE(ret.late_return_eur, 0) AS late_return_eur,
        COALESCE(frt.allocated_freight_eur, 0) AS allocated_freight_eur,
        COALESCE(reb.accrued_rebate_eur, 0) AS accrued_rebate_eur
    FROM deduped_invoices d
    LEFT JOIN {{ link_returns }}(d.order_id) ret USING (order_id)
    LEFT JOIN {{ allocate_freight }}(d.order_id) frt USING (order_id)
    LEFT JOIN {{ accrue_rebates }}(d.order_id) reb USING (order_id)
    GROUP BY 1, 3, 4, 5
)
SELECT
    order_id,
    naive_margin_eur
        - late_return_eur
        - allocated_freight_eur
        - accrued_rebate_eur AS net_contribution_eur,
    CASE
        WHEN (naive_margin_eur - late_return_eur - allocated_freight_eur - accrued_rebate_eur)
             < {{ margin_floor_eur }}
            THEN 'NEGATIVE_NET_MARGIN'
        WHEN late_return_eur > 0
            THEN 'LATE_RETURN_LINKED'
        ELSE 'RECONCILED_OK'
    END AS audit_flag
FROM reconciled_orders;
