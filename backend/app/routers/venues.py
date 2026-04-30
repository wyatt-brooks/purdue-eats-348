from fastapi import APIRouter, Depends, HTTPException
from psycopg2.extras import RealDictCursor
from typing import Optional
from app.database import get_conn
from app.models import VenueIn, VenueOut

router = APIRouter()

_SELECT = """
    SELECT v.id, v.name, v.address, v.category_id, c.name AS category_name,
           v.phone, v.website, v.created_at
    FROM venues v
    JOIN categories c ON v.category_id = c.id
"""

@router.get("", response_model=list[VenueOut])
def list_venues(category_id: Optional[int] = None, conn=Depends(get_conn)):
    try:
        cur = conn.cursor(cursor_factory=RealDictCursor)
        if category_id is not None:
            cur.execute(_SELECT + "WHERE v.category_id = %s ORDER BY v.name", (category_id,))
        else:
            cur.execute(_SELECT + "ORDER BY v.name")
        return cur.fetchall()
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

@router.get("/{venue_id}", response_model=VenueOut)
def get_venue(venue_id: int, conn=Depends(get_conn)):
    try:
        cur = conn.cursor(cursor_factory=RealDictCursor)
        cur.execute(_SELECT + "WHERE v.id = %s", (venue_id,))
        row = cur.fetchone()
        if row is None:
            raise HTTPException(status_code=404, detail="Venue not found")
        return row
    except HTTPException:
        raise
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

@router.post("", response_model=VenueOut, status_code=201)
def create_venue(body: VenueIn, conn=Depends(get_conn)):
    try:
        cur = conn.cursor(cursor_factory=RealDictCursor)
        cur.execute(
            """
            INSERT INTO venues (name, address, category_id, phone, website)
            VALUES (%s, %s, %s, %s, %s)
            RETURNING id
            """,
            (body.name, body.address, body.category_id, body.phone, body.website),
        )
        new_id = cur.fetchone()["id"]
        conn.commit()
        cur.execute(_SELECT + "WHERE v.id = %s", (new_id,))
        return cur.fetchone()
    except Exception as e:
        conn.rollback()
        raise HTTPException(status_code=500, detail=str(e))

@router.put("/{venue_id}", response_model=VenueOut)
def update_venue(venue_id: int, body: VenueIn, conn=Depends(get_conn)):
    try:
        cur = conn.cursor(cursor_factory=RealDictCursor)
        cur.execute(
            """
            UPDATE venues
            SET name = %s, address = %s, category_id = %s, phone = %s, website = %s
            WHERE id = %s
            """,
            (body.name, body.address, body.category_id, body.phone, body.website, venue_id),
        )
        if cur.rowcount == 0:
            conn.rollback()
            raise HTTPException(status_code=404, detail="Venue not found")
        conn.commit()
        cur.execute(_SELECT + "WHERE v.id = %s", (venue_id,))
        return cur.fetchone()
    except HTTPException:
        raise
    except Exception as e:
        conn.rollback()
        raise HTTPException(status_code=500, detail=str(e))

@router.delete("/{venue_id}", status_code=204)
def delete_venue(venue_id: int, conn=Depends(get_conn)):
    try:
        cur = conn.cursor()
        cur.execute("DELETE FROM venues WHERE id = %s", (venue_id,))
        if cur.rowcount == 0:
            conn.rollback()
            raise HTTPException(status_code=404, detail="Venue not found")
        conn.commit()
    except HTTPException:
        raise
    except Exception as e:
        conn.rollback()
        raise HTTPException(status_code=500, detail=str(e))
