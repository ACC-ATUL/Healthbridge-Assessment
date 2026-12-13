{% docs risk_tier %}
Risk band derived from the member's HCC `risk_score`:

| risk_tier | rule |
|---|---|
| **High** | risk score **2.5 or more** |
| **Medium** | risk score **1.5 up to (not including) 2.5** |
| **Low** | risk score **below 1.5** |

A higher score means a more complex, costlier member.
{% enddocs %}

{% docs needs_care_outreach %}
`TRUE` when a member has **more than 3 open care gaps AND a risk score above 2.0**.
This is the same rule used for the Cortex Analyst question in T-12 ("which members have more than 3 open care gaps
and a risk score above 2.0?"). Care managers use it to prioritise outreach.
{% enddocs %}
