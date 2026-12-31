"""Public data contract for the Order-to-Cash Net Margin Leakage workflow.

Production rebate attribution, late-return matching, and freight allocation
logic are maintained in a private repository and omitted from this preview.
"""

from dataclasses import dataclass
from typing import Literal

LeakageType = Literal[
    "LATE_RETURN",
    "OFF_INVOICE_REBATE",
    "UNALLOCATED_FREIGHT",
    "PRICE_OVERRIDE",
]


@dataclass(frozen=True)
class MarginLeakageFinding:
    order_ref: str
    customer_segment: str
    sku_group: str
    leakage_type: LeakageType
    gross_revenue_eur: float
    leakage_eur: float
    net_margin_impact_pct: float
    audit_ref: str


def run_margin_leakage_audit(
    orders_path: str,
    credits_path: str,
    freight_path: str,
) -> list[MarginLeakageFinding]:
    """Reconcile order-to-cash exports to quantify hidden net margin leakage."""
    raise NotImplementedError(
        "Private commercial engine. Request a sample report or internal license."
    )
