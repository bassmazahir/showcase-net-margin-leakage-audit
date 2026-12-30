# Reconciliation & Audit Rules (Read-Only Specification)

This document lists the validation checks applied to synthetic Order-to-Cash exports. Executable scripts and threshold parameters remain private.

## Check Matrix

| Rule ID | Input Scope | Condition Checked | Assigned Flag | Business Action |
| :--- | :--- | :--- | :--- | :--- |
| R-01 | ERP invoice lines | Repeated (invoice_id, line_number, sku, net_amount) key | DUPLICATE_LINE_DROPPED | Exclude duplicate row before revenue aggregation |
| R-02 | WMS returns vs. ERP orders | Return posted in a later accounting month matching an earlier order_id | LATE_RETURN_LINKED | Deduct return value from the original order margin |
| R-03 | Carrier bills vs. shipments | Freight bill linked via shipment_id to order_id | FREIGHT_ALLOCATED | Allocate actual shipping cost to order contribution |
| R-04 | Commercial rebate sheet | Off-invoice volume rebate active for customer and period | REBATE_APPLIED | Subtract accrued rebate from gross order margin |
| R-05 | Reconciled order view | net_contribution_margin < 0 after rules R-01 to R-04 | NEGATIVE_NET_MARGIN | Hold discount renewal for commercial review |
