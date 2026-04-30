from fastapi import APIRouter, Depends, HTTPException
from psycopg2.extras import RealDictCursor
from app.database import get_conn
from app.models import CategoryOut

router = APIRouter()

@router.get("", response_model=list[CategoryOut])
def list_categories(conn=Depends(get_conn)):
    try:
        cur = conn.cursor(cursor_factory=RealDictCursor)
        cur.execute("SELECT id, name FROM categories ORDER BY name")
        return cur.fetchall()
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))
