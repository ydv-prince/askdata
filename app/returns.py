import psycopg
from fastapi import APIRouter, HTTPException, Request
from psycopg.rows import dict_row
from psycopg_pool import PoolTimeout

from app.schemas import CategoryReturnRate

router = APIRouter(prefix="/returns", tags=["returns"])

# Same definition as Q1 in sql/practice.sql:
# returned non-cancelled items / all non-cancelled items, per category.
RETURN_RATE_BY_CATEGORY_SQL = """
SELECT p.category,
       COUNT(*) FILTER (WHERE oi.returned_at IS NOT NULL) AS returned_items,
       COUNT(*) AS total_items,
       ROUND(
           100.0 * COUNT(*) FILTER (WHERE oi.returned_at IS NOT NULL)
           / NULLIF(COUNT(*), 0),
           2
       ) AS return_rate_pct
FROM order_items oi
JOIN products p ON p.id = oi.product_id
WHERE oi.status <> 'Cancelled'
GROUP BY p.category
ORDER BY return_rate_pct DESC, p.category
"""


@router.get("/by-category", response_model=list[CategoryReturnRate])
def return_rate_by_category(request: Request):
    pool = request.app.state.pool
    try:
        with pool.connection() as conn, conn.cursor(row_factory=dict_row) as cur:
            cur.execute(RETURN_RATE_BY_CATEGORY_SQL)
            rows = cur.fetchall()
    except (psycopg.Error, PoolTimeout):
        # Log the real error on the server; don't expose database details to clients
        raise HTTPException(status_code=503, detail="Database unavailable")

    return [
        CategoryReturnRate(
            category=row["category"],
            returned_items=row["returned_items"],
            total_items=row["total_items"],
            return_rate_pct=float(row["return_rate_pct"]),
        )
        for row in rows
    ]