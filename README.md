# Net Margin Leakage Audit (Order-to-Cash)

Read-only portfolio case study (synthetic data): Reconciles ERP sales invoices, WMS returns, off-invoice commercial rebates, and carrier freight bills using Google Colab (Python + DuckDB SQL).

> Access note: Source notebooks, transformation queries, and rule parameters are intentionally excluded from this public repository. Reviewers can inspect the design, reconciliation logic, and synthetic before/after evidence below. A live walkthrough in Google Colab is available during interviews.

## 1. Business Problem

Standard commercial reports often estimate margin as invoiced revenue - standard product cost. Across disconnected exports, three recurring defects hide loss-making orders:

- Late returns: merchandise arrives in the following accounting period without an active link to the original order line.
- Off-invoice rebates: volume discounts sit in commercial spreadsheets rather than on invoice lines.
- Unallocated freight: carrier bills arrive later referencing shipment IDs that differ from sales order IDs.

## 2. Conceptual Workflow

1. Raw intake: load four synthetic CSV exports into isolated DuckDB staging tables without altering source keys or amounts.
2. Key & period alignment: standardize dates to ISO format, normalize amounts to EUR, and map shipment IDs back to original order lines.
3. Exception tagging: classify duplicate invoice lines, orphan return records, missing carrier allocations, and negative net margins before aggregation.
4. Decision view: output one reconciled net contribution margin table by order, product, and customer.

## 3. Sample Before / After Evidence (Synthetic Data)

| Order ID | Gross Revenue | Naive Margin | Defect Isolated | Net Contribution Margin | Audit Flag |
| :--- | ---: | ---: | :--- | ---: | :--- |
| ORD-1041 | 1,200.00 EUR | 360.00 EUR (30.0%) | Next-month return (-240.00 EUR) + freight (-65.00 EUR) | 55.00 EUR (4.6%) | LATE_RETURN_LINKED |
| ORD-1048 | 850.00 EUR | 212.50 EUR (25.0%) | Off-invoice rebate (-180.00 EUR) + express freight (-72.00 EUR) | -39.50 EUR (-4.6%) | NEGATIVE_NET_MARGIN |
| ORD-1055 | 2,400.00 EUR | 672.00 EUR (28.0%) | Duplicate invoice line excluded (-2,400.00 EUR gross) | 672.00 EUR (28.0%) | DUPLICATE_LINE_DROPPED |

## 4. Operational Decision Enabled

Commercial and operations teams can pause discount renewals on any account generating repeated NEGATIVE_NET_MARGIN flags instead of rewarding high gross revenue that loses money after returns and shipping.

## 5. Repository Contents

- README.md — case overview, synthetic before/after evidence, and business decision enabled.
- audit-rules.md — read-only validation matrix (R-01 to R-05).
- logic-preview.sql — selected non-runnable DuckDB SQL excerpt.

## 5. Repository Contents

- README.md — case overview, synthetic before/after evidence, and business decision enabled.
- audit-rules.md — read-only validation matrix (R-01 to R-05).
- logic-preview.md — selected non-runnable DuckDB SQL excerpt.
