-- T-24 singular test #1: a claim is never paid more than its allowed amount.
-- A singular test returns the FAILING rows; it passes when it returns no rows.
-- One cent of tolerance is allowed for rounding.
select
    claim_id,
    allowed_amount,
    paid_amount,
    paid_amount - allowed_amount as overpaid_by
from {{ ref('fct_claims') }}
where paid_amount > allowed_amount + 0.01
