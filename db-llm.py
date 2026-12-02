"""
Chip Manufacturing Database - LLM version.

Menu options 1-10 run the original hand-written SQL
Options 11-21 have an LLM (Google Gemini) turn a plain-English request into SQL,
prints the generated SQL, then runs it against PostgreSQL

To run, you need: GEMINI API key in a file gemini_key.txt, and a PostgreSQL database initialized
Run:
    python db-llm.py
"""

import os
import re
import sys

import psycopg2
from openai import OpenAI
from pathlib import Path

# ---------------------------------------------------------------------------
# Database connection (same as db-final.py)
# ---------------------------------------------------------------------------
DB_SETTINGS = {
    "host": "localhost",
    "port": 5432,
    "dbname": "chipdb",         #change this to your own database name
    "user": "postgres",         #change this to your own username
    "password": "",    #change this to your own password
}

conn = psycopg2.connect(**DB_SETTINGS)

# ---------------------------------------------------------------------------
# LLM setup (Gemini, from Google Cloud AI Studio. Runs off free tier)
# ---------------------------------------------------------------------------
api_key = os.environ.get("GEMINI_API_KEY")
key_file = Path(__file__).with_name("gemini_key.txt")
if not api_key and key_file.exists():
    api_key = key_file.read_text().strip()
if not api_key:
    sys.exit("No Gemini API key found. Put it in gemini_key.txt next to db-llm.py. A free key is available from Google Cloud AI Studio: https://aistudio.google.com/")

llm = OpenAI(
    api_key=api_key,
    base_url="https://generativelanguage.googleapis.com/v1beta/openai/",
    max_retries=1,  # retry automatically when Google is busy (503 errors), low to account for free token usage limits
)

# if you get "model not found", copy the current Flash model name from AI Studio
MODEL = "gemini-3.5-flash-lite"

# what the LLM knows about the database, only the tables our features use
# if a generated query is wrong, add a hint to the Notes section to resolve
SCHEMA = """
simulation_run(run_id, run_name, end_time)
    -- one row per experiment; run_name like '3-3-0-256'; end_time in minutes
machine(machine_id, machine_name, machine_type)
    -- machine_id like 'a1', 'b2'
product(product_id, product_name)
    -- product_name is 'Pa', 'Pb' or 'TW'
wafer_lot(lot_id, run_id, lot_code, product_id, release_time)
process_event(event_id, run_id, machine_id, lot_id, route_id, step_id,
              proc_entry_time, proc_end_time)
    -- one row per lot processed at one step on one machine
state_interval(state_id, machine_id, run_id, state_code,
               state_start_time, state_end_time)
    -- one row per period a machine spent in one state
state_type(state_code, state_status)
    -- state_code values include 'IDLE' and 'BUSY' (uppercase)

Notes:
- All times are simulation minutes. One day = 1440 minutes.
  Day number = FLOOR(time / 1440) + 1.
- A wafer lot is finished (counts as chip output) when it has a
  process_event with step_id = 12.
- Duration of a state interval = state_end_time - state_start_time.
- To filter by experiment, join simulation_run and use run_name.
- Round decimal results to 1 or 2 places with ROUND(x::numeric, n).
- Give result columns short readable aliases.
"""

SYSTEM_PROMPT = (
    "You translate requests into exactly ONE PostgreSQL statement for this schema:\n"
    + SCHEMA
    + "\nReply with only the SQL statement. No explanation, no markdown, no comments."
)


def text_to_sql(request):
    """Send an English request to Gemini and return the SQL it writes."""
    resp = llm.chat.completions.create(
        model=MODEL,
        reasoning_effort="low",
        messages=[
            {"role": "system", "content": SYSTEM_PROMPT},
            {"role": "user", "content": request},
        ],
    )
    sql = resp.choices[0].message.content.strip()
    # strip ```sql fences if the model adds them anyway
    sql = re.sub(r"^```(?:sql)?\s*|\s*```$", "", sql, flags=re.IGNORECASE).strip()
    return sql


def run_llm(request, writes=False):
    """
    Translate the request to SQL, show it, and run it.
    writes=False: runs in a READ ONLY
    writes=True:  asks for confirmation before running (add/update/delete)
    """
    print(f'\nAsking Gemini: "{request}"')
    try:
        sql = text_to_sql(request)
    except Exception as e:
        print("LLM request failed:", e)
        return

    print("\nGenerated SQL:\n" + sql + "\n")

    # free-text questions that turn out to change data still ask first
    if not writes and re.match(r"\s*(insert|update|delete)\b", sql, re.IGNORECASE):
        print("This SQL changes data.")
        writes = True

    if writes:
        if input("Run this SQL? (y/n): ").strip().lower() != "y":
            print("Cancelled.")
            return

    try:
        conn.rollback()  # start a clean transaction
        with conn.cursor() as cur:
            if not writes:
                cur.execute("SET TRANSACTION READ ONLY;")
            cur.execute(sql)
            if cur.description:  # the query returned rows
                print_rows(cur)
            else:
                print(f"{cur.rowcount} row(s) affected.")
        conn.commit()
    except Exception as e:
        conn.rollback()
        print("Query failed:", e)


# ---------------------------------------------------------------------------
# ORIGINAL FEATURES (hand-written SQL, unchanged from db-final.py)
# ---------------------------------------------------------------------------

# Base machine editing, ability to add, update, and delete machines
def add_machine():
    machine_id = input("New machine ID (e.g. h1): ").strip()
    machine_name = input("Machine name: ").strip()
    try:
        with conn.cursor() as cur:
            cur.execute(
                "INSERT INTO machine (machine_id, machine_name) VALUES (%s, %s);",
                (machine_id, machine_name),
            )
        conn.commit()
        print(f"Machine {machine_id} added.")
    except Exception as e:
        conn.rollback()
        print("Could not add machine:", e)


def update_machine():
    machine_id = input("ID of the machine to update: ").strip()
    new_name = input("New machine name: ").strip()
    try:
        with conn.cursor() as cur:
            cur.execute(
                "UPDATE machine SET machine_name = %s WHERE machine_id = %s;",
                (new_name, machine_id),
            )
            changed = cur.rowcount
        conn.commit()
        if changed == 0:
            print(f"No machine with ID {machine_id}.")
        else:
            print(f"Machine {machine_id} updated.")
    except Exception as e:
        conn.rollback()
        print("Could not update machine:", e)


def delete_machine():
    machine_id = input("ID of the machine to delete: ").strip()
    try:
        with conn.cursor() as cur:
            cur.execute("DELETE FROM machine WHERE machine_id = %s;", (machine_id,))
            changed = cur.rowcount
        conn.commit()
        if changed == 0:
            print(f"No machine with ID {machine_id}.")
        else:
            print(f"Machine {machine_id} deleted.")
    except Exception as e:
        conn.rollback()
        print("Could not delete machine:", e)


# Functions for Person 2 & 3 can be implemented here
# Person 2 Code:
# Report 1: which machines were idle a lot during one run?
def idle_machines_report():
    run_name = input("Run name (e.g. 3-3-0-256): ").strip()
    min_minutes = input("Only show machines idle at least this many minutes: ").strip()
    try:
        with conn.cursor() as cur:
            cur.execute(
                """
                SELECT m.machine_name, ROUND(SUM(si.state_end_time - si.state_start_time)::numeric, 1) AS idle_minutes
                FROM state_interval si
                JOIN machine m ON m.machine_id = si.machine_id
                JOIN simulation_run r ON r.run_id = si.run_id
                WHERE r.run_name = %s AND si.state_code = 'IDLE'
                GROUP BY m.machine_name
                HAVING SUM(si.state_end_time - si.state_start_time) >= %s
                ORDER BY idle_minutes DESC;
                """,
                (run_name, min_minutes),
            )
            rows = cur.fetchall()
        conn.commit()

        if len(rows) == 0:
            print("No machines matched.")
        else:
            print(f"\nMachine      Idle minutes")
            for machine_name, idle_minutes in rows:
                print(f"{machine_name:<12} {idle_minutes}")
    except Exception as e:
        conn.rollback()
        print("Could not run report:", e)


# Report 2: how many lots did each run finish, and how fast?
def throughput_report():
    try:
        with conn.cursor() as cur:
            cur.execute("""
                SELECT r.run_name,
                       COUNT(*) AS lots_finished,
                       ROUND((r.end_time / 1440)::numeric, 2) AS days,
                       ROUND((COUNT(*) / (r.end_time / 1440))::numeric, 2) AS lots_per_day
                FROM simulation_run r
                JOIN process_event pe ON pe.run_id = r.run_id
                WHERE pe.step_id = 12
                GROUP BY r.run_name, r.end_time
                ORDER BY lots_per_day DESC;
                """)
            rows = cur.fetchall()
        conn.commit()

        print(f"\nRun            Lots   Days   Lots/day")
        for run_name, lots, days, lots_per_day in rows:
            print(f"{run_name:<14} {lots:<6} {days:<6} {lots_per_day}")
    except Exception as e:
        conn.rollback()
        print("Could not run report:", e)


# Q1: which machines were busy the most (across all runs)?
def most_load():
    try:
        with conn.cursor() as cur:
            cur.execute("""
                SELECT m.machine_name, ROUND(SUM(si.state_end_time - si.state_start_time)::numeric, 1) AS busy_minutes
                FROM state_interval si
                JOIN machine m ON m.machine_id = si.machine_id
                WHERE si.state_code = 'BUSY'
                GROUP BY m.machine_name
                ORDER BY busy_minutes DESC;
                """)
            rows = cur.fetchall()
        conn.commit()

        print(f"\nMachine      Busy minutes")
        for machine_name, busy_minutes in rows:
            print(f"{machine_name:<12} {busy_minutes}")
    except Exception as e:
        conn.rollback()
        print("Could not run report:", e)


# Q2: which machines were idle the longest (across all runs)?
def idle_longest():
    try:
        with conn.cursor() as cur:
            cur.execute("""
                SELECT m.machine_name,
                       ROUND(SUM(si.state_end_time - si.state_start_time)::numeric, 1) AS total_idle,
                       ROUND(MAX(si.state_end_time - si.state_start_time)::numeric, 1) AS longest_idle,
                       ROUND(AVG(si.state_end_time - si.state_start_time)::numeric, 1) AS average_idle
                FROM state_interval si
                JOIN machine m ON m.machine_id = si.machine_id
                WHERE si.state_code = 'IDLE'
                GROUP BY m.machine_name
                ORDER BY total_idle DESC;
                """)
            rows = cur.fetchall()
        conn.commit()

        print(f"\nMachine      Total idle   Longest idle   Average idle")
        for machine_name, total_idle, longest_idle, average_idle in rows:
            print(
                f"{machine_name:<12} {total_idle:<12} {longest_idle:<14} {average_idle}"
            )
    except Exception as e:
        conn.rollback()
        print("Could not run report:", e)


# End of person 2 code

# ---------------------------------------------------------------------------
# Person 3: Proposal questions 3-5
# Notes:
#   - Each simulation run is one "experiment" (run_name like 12-18-6-1541).
#   - A wafer lot counts as finished "chip output" when it completes step 12,
#     the last step of every route.
#   - Simulation time is in minutes, so day = floor(time / 1440) + 1.
# ---------------------------------------------------------------------------


def print_rows(cur):
    # prints the result of the last query as a simple lined-up table
    rows = cur.fetchall()
    headers = [col[0] for col in cur.description]
    if not rows:
        print("(no results)")
        return
    text_rows = [["" if v is None else str(v) for v in row] for row in rows]
    widths = [len(h) for h in headers]
    for row in text_rows:
        for i, v in enumerate(row):
            widths[i] = max(widths[i], len(v))
    print("  ".join(h.ljust(widths[i]) for i, h in enumerate(headers)))
    print("  ".join("-" * w for w in widths))
    for row in text_rows:
        print("  ".join(v.ljust(widths[i]) for i, v in enumerate(row)))
    print(f"({len(rows)} rows)")


def list_runs():
    with conn.cursor() as cur:
        cur.execute("SELECT run_name FROM simulation_run ORDER BY run_id;")
        return [r[0] for r in cur.fetchall()]


def ask_run(prompt, allow_blank=True, show_list=True):
    # asks for a run name; blank means all runs (if allowed)
    runs = list_runs()
    if show_list:
        print("Experiments (runs):", ", ".join(runs))
    while True:
        name = input(prompt).strip()
        if name == "" and allow_blank:
            return None
        if name in runs:
            return name
        print("Unknown run name, try again.")


def ask_int(prompt, default):
    text = input(prompt).strip()
    if text == "":
        return default
    try:
        return int(text)
    except ValueError:
        print(f"Not a number, using {default}.")
        return default


# Q3: How many wafer lots did each machine process?
def lots_per_machine():
    run = ask_run("Run name (blank for all runs): ")
    min_lots = ask_int(
        "Only show machines with at least how many lots? (blank = 0): ", 0
    )
    try:
        with conn.cursor() as cur:
            cur.execute(
                """
                SELECT m.machine_id,
                       m.machine_name,
                       COUNT(DISTINCT pe.lot_id) AS lots_processed,
                       COUNT(pe.event_id)        AS process_steps
                FROM machine m
                LEFT JOIN (process_event pe
                           JOIN simulation_run r ON r.run_id = pe.run_id)
                       ON pe.machine_id = m.machine_id
                      AND (%(run)s IS NULL OR r.run_name = %(run)s)
                GROUP BY m.machine_id, m.machine_name
                HAVING COUNT(DISTINCT pe.lot_id) >= %(min)s
                ORDER BY lots_processed DESC, m.machine_id;
                """,
                {"run": run, "min": min_lots},
            )
            print(f"\nWafer lots processed per machine ({run or 'all runs'}):")
            print_rows(cur)
    except Exception as e:
        conn.rollback()
        print("Could not run report:", e)


# Q4: What was the total chip output by day?
def output_by_day():
    run = ask_run("Run name (blank for all runs): ")
    try:
        with conn.cursor() as cur:
            cur.execute(
                """
                SELECT FLOOR(pe.proc_end_time / 1440)::INT + 1 AS day,
                       COUNT(*) AS lots_completed,
                       SUM(CASE WHEN p.product_name = 'Pa' THEN 1 ELSE 0 END) AS pa,
                       SUM(CASE WHEN p.product_name = 'Pb' THEN 1 ELSE 0 END) AS pb,
                       SUM(CASE WHEN p.product_name = 'TW' THEN 1 ELSE 0 END) AS tw
                FROM process_event pe
                JOIN wafer_lot w      ON w.lot_id = pe.lot_id
                JOIN product p        ON p.product_id = w.product_id
                JOIN simulation_run r ON r.run_id = pe.run_id
                WHERE pe.step_id = 12
                  AND (%(run)s IS NULL OR r.run_name = %(run)s)
                GROUP BY day
                ORDER BY day;
                """,
                {"run": run},
            )
            print(f"\nCompleted wafer lots by simulation day ({run or 'all runs'}):")
            print_rows(cur)
    except Exception as e:
        conn.rollback()
        print("Could not run report:", e)


# Q5: What was the difference in output between experiments?
def compare_experiments():
    run_a = ask_run("First run name: ", allow_blank=False)
    run_b = ask_run("Second run name: ", allow_blank=False, show_list=False)
    try:
        with conn.cursor() as cur:
            # completed lots per product, side by side
            cur.execute(
                """
                SELECT p.product_name AS product,
                       COUNT(d.lot_id) FILTER (WHERE d.run_name = %(a)s) AS run_a,
                       COUNT(d.lot_id) FILTER (WHERE d.run_name = %(b)s) AS run_b,
                       COUNT(d.lot_id) FILTER (WHERE d.run_name = %(b)s)
                         - COUNT(d.lot_id) FILTER (WHERE d.run_name = %(a)s) AS difference
                FROM product p
                LEFT JOIN (
                    SELECT r.run_name, w.lot_id, w.product_id
                    FROM process_event pe
                    JOIN wafer_lot w      ON w.lot_id = pe.lot_id
                    JOIN simulation_run r ON r.run_id = pe.run_id
                    WHERE pe.step_id = 12 AND r.run_name IN (%(a)s, %(b)s)
                ) d ON d.product_id = p.product_id
                GROUP BY p.product_id, p.product_name
                ORDER BY p.product_id;
                """,
                {"a": run_a, "b": run_b},
            )
            print(
                f"\nCompleted lots by product (run_a = {run_a}, run_b = {run_b}, difference = b - a):"
            )
            print_rows(cur)

            # overall totals, finish time and throughput per run
            cur.execute(
                """
                SELECT r.run_name,
                       COUNT(*) AS lots_completed,
                       ROUND(MAX(pe.proc_end_time)::NUMERIC / 1440, 2) AS days_to_finish,
                       ROUND(COUNT(*) / (MAX(pe.proc_end_time)::NUMERIC / 1440), 2) AS lots_per_day
                FROM process_event pe
                JOIN simulation_run r ON r.run_id = pe.run_id
                WHERE pe.step_id = 12 AND r.run_name IN (%(a)s, %(b)s)
                GROUP BY r.run_name
                ORDER BY lots_per_day DESC;
                """,
                {"a": run_a, "b": run_b},
            )
            print("\nOverall output:")
            print_rows(cur)
    except Exception as e:
        conn.rollback()
        print("Could not run report:", e)


# ---------------------------------------------------------------------------
# LLM FEATURES: each one builds an English request and Gemini writes the SQL. Provides same functionality as above, but the SQL is generated by the LLM
# ---------------------------------------------------------------------------
def llm_add_machine():
    machine_id = input("New machine ID (e.g. h1): ").strip()
    machine_name = input("Machine name: ").strip()
    run_llm(
        f"Add a new machine with machine_id '{machine_id}' "
        f"and machine_name '{machine_name}'.",
        writes=True,
    )


def llm_update_machine():
    machine_id = input("ID of the machine to update: ").strip()
    new_name = input("New machine name: ").strip()
    run_llm(
        f"Change the machine_name of the machine with machine_id "
        f"'{machine_id}' to '{new_name}'.",
        writes=True,
    )


def llm_delete_machine():
    machine_id = input("ID of the machine to delete: ").strip()
    run_llm(
        f"Delete the machine with machine_id '{machine_id}'.",
        writes=True,
    )


def llm_idle_machines_report():
    run = ask_run("Run name: ", allow_blank=False)
    min_minutes = ask_int("Only show machines idle at least this many minutes: ", 0)
    run_llm(
        f"For run '{run}', list each machine's name and total IDLE minutes, "
        f"only machines idle at least {min_minutes} minutes in total, "
        f"most idle first."
    )


def llm_throughput_report():
    run_llm(
        "For each run, show the run name, how many lots finished, how many "
        "days the run lasted (end_time / 1440), and lots finished per day. "
        "Highest lots per day first."
    )


def llm_most_load():
    run_llm(
        "Across all runs, which machines were busy the most? Show machine name "
        "and total BUSY minutes, highest first."
    )


def llm_idle_longest():
    run_llm(
        "Across all runs, show each machine's name with its total, longest, "
        "and average IDLE interval length in minutes, ordered by total idle "
        "time, highest first."
    )


def llm_lots_per_machine():
    run = ask_run("Run name (blank for all runs): ")
    min_lots = ask_int("Only show machines with at least how many lots? (blank = 0): ", 0)
    scope = f"in run '{run}'" if run else "across all runs"
    run_llm(
        f"For every machine {scope}, show machine id, machine name, the number "
        f"of distinct wafer lots it processed, and its number of process events. "
        f"Include machines with zero lots. Only show machines with at least "
        f"{min_lots} lots. Most lots first."
    )


def llm_output_by_day():
    run = ask_run("Run name (blank for all runs): ")
    scope = f"in run '{run}'" if run else "across all runs"
    run_llm(
        f"Show total chip output by simulation day {scope}: for each day, the "
        f"number of lots finished that day, plus separate counts for products "
        f"Pa, Pb and TW. Order by day."
    )


def llm_compare_experiments():
    run_a = ask_run("First run name: ", allow_blank=False)
    run_b = ask_run("Second run name: ", allow_blank=False, show_list=False)
    run_llm(
        f"Compare finished lots between run '{run_a}' and run '{run_b}': for "
        f"each product, show lots finished in '{run_a}' (as run_a), lots "
        f"finished in '{run_b}' (as run_b), and the difference run_b - run_a. "
        f"Include every product."
    )
    run_llm(
        f"For runs '{run_a}' and '{run_b}', show run name, lots finished, days "
        f"to finish (latest step 12 proc_end_time / 1440), and lots per day. "
        f"Highest lots per day first."
    )


def llm_ask_anything():
    question = input("Ask a question about the database: ").strip()
    if question:
        run_llm(question)


# ---------------------------------------------------------------------------
# Primary Menu
#   Options 1-10 run the original hand-written SQL, options 11-21 have the LLM generate SQL from English requests
# ---------------------------------------------------------------------------
MENU = {
    # original hand-written SQL
    "1": ("Add machine", add_machine),
    "2": ("Update machine", update_machine),
    "3": ("Delete machine", delete_machine),
    "4": ("Idle machines report", idle_machines_report),
    "5": ("Throughput per run report", throughput_report),
    "6": ("Q1: Machines under the most load", most_load),
    "7": ("Q2: Machines idle the longest", idle_longest),
    "8": ("Q3: Wafer lots processed per machine", lots_per_machine),
    "9": ("Q4: Total chip output by day", output_by_day),
    "10": ("Q5: Compare output between experiments", compare_experiments),
    # LLM-generated SQL
    "11": ("Add machine", llm_add_machine),
    "12": ("Update machine", llm_update_machine),
    "13": ("Delete machine", llm_delete_machine),
    "14": ("Idle machines report", llm_idle_machines_report),
    "15": ("Throughput per run report", llm_throughput_report),
    "16": ("Q1: Machines under the most load", llm_most_load),
    "17": ("Q2: Machines idle the longest", llm_idle_longest),
    "18": ("Q3: Wafer lots processed per machine", llm_lots_per_machine),
    "19": ("Q4: Total chip output by day", llm_output_by_day),
    "20": ("Q5: Compare output between experiments", llm_compare_experiments),
    "21": ("Ask your own question (free text)", llm_ask_anything),
}


def main():
    while True:
        print("\n=== Chip Manufacturing Database ===")
        for key, (label, _) in MENU.items():
            if key == "1":
                print("-- Hand-written SQL --")
            elif key == "11":
                print("-- LLM-generated SQL (Gemini) --")
            print(f"{key}. {label}")
        print("0. Quit")

        choice = input("Choose an option: ").strip()
        if choice == "0":
            break
        elif choice in MENU:
            MENU[choice][1]()
        else:
            print("Invalid option, try again.")

    conn.close()
    print("Goodbye.")


if __name__ == "__main__":
    main()
