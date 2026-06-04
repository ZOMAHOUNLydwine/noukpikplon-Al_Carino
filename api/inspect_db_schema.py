from sqlalchemy import inspect
from app.db.session import engine

def inspect_tables():
    inspector = inspect(engine)
    for table_name in inspector.get_table_names():
        if "flashcard" in table_name or "exercise" in table_name:
            print(f"Table: {table_name}")
            for column in inspector.get_columns(table_name):
                print(f"  Column: {column['name']} ({column['type']})")

if __name__ == "__main__":
    inspect_tables()
