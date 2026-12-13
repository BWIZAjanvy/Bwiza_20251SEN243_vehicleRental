import os
import oracledb

# Set environment variables before running, or replace defaults locally (never commit passwords!)
DB_USER = os.getenv("ORA_USER", "JANVIERE_ADMIN")
DB_PASS = os.getenv("ORA_PASS", "CHANGE_ME")
DB_DSN  = os.getenv("ORA_DSN", "localhost:1521/D_20251SEN243_JANVIERE_RENT_DB")

def main():
    with oracledb.connect(user=DB_USER, password=DB_PASS, dsn=DB_DSN) as conn:
        with conn.cursor() as cur:
            cur.execute("SELECT SYS_CONTEXT('USERENV', 'CON_NAME'), USER FROM DUAL")
            pdb_name, current_user = cur.fetchone()
            print(f"\nConnected PDB: {pdb_name} | User: {current_user}")

            print("\n--- Active Guard Triggers ---")
            cur.execute("""
                SELECT trigger_name, table_name, status
                FROM   all_triggers
                WHERE  owner = 'JANVIERE_ADMIN'
                ORDER  BY trigger_name
            """)
            for trig, tbl, status in cur.fetchall():
                print(f"  {trig:<32} ON {tbl:<12} [{status}]")

            print("\n--- Latest 5 RENTAL_AUDIT_LOG Events ---")
            cur.execute("""
                SELECT audit_id, table_name, operation, status, details
                FROM   JANVIERE_ADMIN.RENTAL_AUDIT_LOG
                ORDER  BY audit_id DESC
                FETCH  FIRST 5 ROWS ONLY
            """)
            for aid, tbl, op, st, det in cur.fetchall():
                print(f"  #{aid:<3} | {tbl:<10} | {op:<6} | {st:<7} | {det}")

if __name__ == "__main__":
    main()