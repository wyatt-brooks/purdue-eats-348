from fastapi import APIRouter, Depends, HTTPException
from psycopg2.extras import RealDictCursor
from typing import Optional
from app.database import get_conn
from app.models import ReviewIn, ReviewOut, ReviewReport

router = APIRouter()

_SELECT = """
    SELECT r.id, r.venue_id, v.name AS venue_name, r.reviewer_name,
           r.rating, r.body, r.visited_on, r.created_at
    FROM reviews r
    JOIN venues v ON r.venue_id = v.id
"""

@router.get("/report", response_model=ReviewReport)
def get_report(
    min_rating: Optional[int] = None,
    max_rating: Optional[int] = None,
    category_id: Optional[int] = None,
    venue_id: Optional[int] = None,
    conn=Depends(get_conn),
):
    try:
        cur = conn.cursor(cursor_factory=RealDictCursor)

        conditions: list[str] = []
        params: list = []

        if min_rating is not None:
            conditions.append("r.rating >= %s")
            params.append(min_rating)
        if max_rating is not None:
            conditions.append("r.rating <= %s")
            params.append(max_rating)
        if category_id is not None:
            conditions.append("v.category_id = %s")
            params.append(category_id)
        if venue_id is not None:
            conditions.append("r.venue_id = %s")
            params.append(venue_id)

        where = ("WHERE " + " AND ".join(conditions)) if conditions else ""

        sql = f"""
            SELECT r.id, r.venue_id, v.name AS venue_name, r.reviewer_name,
                   r.rating, r.body, r.visited_on, r.created_at
            FROM reviews r
            JOIN venues v ON r.venue_id = v.id
            {where}
            ORDER BY r.created_at DESC
        """
        cur.execute(sql, params)
        rows = cur.fetchall()

        if rows:
            ratings = [r["rating"] for r in rows]
            avg = round(sum(ratings) / len(ratings), 2)
            mn = min(ratings)
            mx = max(ratings)
        else:
            avg = mn = mx = None

        return ReviewReport(
            reviews=[ReviewOut(**dict(r)) for r in rows],
            count=len(rows),
            avg_rating=avg,
            min_rating=mn,
            max_rating=mx,
        )
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

@router.get("", response_model=list[ReviewOut])
def list_reviews(venue_id: Optional[int] = None, conn=Depends(get_conn)):
    try:
        cur = conn.cursor(cursor_factory=RealDictCursor)
        if venue_id is not None:
            cur.execute(_SELECT + "WHERE r.venue_id = %s ORDER BY r.created_at DESC", (venue_id,))
        else:
            cur.execute(_SELECT + "ORDER BY r.created_at DESC")
        return cur.fetchall()
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

@router.get("/{review_id}", response_model=ReviewOut)
def get_review(review_id: int, conn=Depends(get_conn)):
    try:
        cur = conn.cursor(cursor_factory=RealDictCursor)
        cur.execute(_SELECT + "WHERE r.id = %s", (review_id,))
        row = cur.fetchone()
        if row is None:
            raise HTTPException(status_code=404, detail="Review not found")
        return row
    except HTTPException:
        raise
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

@router.post("", response_model=ReviewOut, status_code=201)
def create_review(body: ReviewIn, conn=Depends(get_conn)):
    try:
        cur = conn.cursor(cursor_factory=RealDictCursor)
        cur.execute(
            """
            INSERT INTO reviews (venue_id, reviewer_name, rating, body, visited_on)
            VALUES (%s, %s, %s, %s, %s)
            RETURNING id
            """,
            (body.venue_id, body.reviewer_name, body.rating, body.body, body.visited_on),
        )
        new_id = cur.fetchone()["id"]
        conn.commit()
        cur.execute(_SELECT + "WHERE r.id = %s", (new_id,))
        return cur.fetchone()
    except Exception as e:
        conn.rollback()
        raise HTTPException(status_code=500, detail=str(e))

@router.put("/{review_id}", response_model=ReviewOut)
def update_review(review_id: int, body: ReviewIn, conn=Depends(get_conn)):
    try:
        cur = conn.cursor(cursor_factory=RealDictCursor)
        cur.execute(
            """
            UPDATE reviews
            SET venue_id = %s, reviewer_name = %s, rating = %s, body = %s, visited_on = %s
            WHERE id = %s
            """,
            (body.venue_id, body.reviewer_name, body.rating, body.body, body.visited_on, review_id),
        )
        if cur.rowcount == 0:
            conn.rollback()
            raise HTTPException(status_code=404, detail="Review not found")
        conn.commit()
        cur.execute(_SELECT + "WHERE r.id = %s", (review_id,))
        return cur.fetchone()
    except HTTPException:
        raise
    except Exception as e:
        conn.rollback()
        raise HTTPException(status_code=500, detail=str(e))

@router.delete("/{review_id}", status_code=204)
def delete_review(review_id: int, conn=Depends(get_conn)):
    try:
        cur = conn.cursor()
        cur.execute("DELETE FROM reviews WHERE id = %s", (review_id,))
        if cur.rowcount == 0:
            conn.rollback()
            raise HTTPException(status_code=404, detail="Review not found")
        conn.commit()
    except HTTPException:
        raise
    except Exception as e:
        conn.rollback()
        raise HTTPException(status_code=500, detail=str(e))
