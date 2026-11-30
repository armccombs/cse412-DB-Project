import psycopg2

# db connection settings
# need to be changed for the individual user
DB_SETTINGS = {
    "host": "localhost",
    "port": 5432,
    "dbname": "chipdb", #this probably needs to be changed for however your local is set up
    "user": "ethankoo",
    "password": "", #set password as needed lol
}

conn = psycopg2.connect(**DB_SETTINGS)


# Base machine editing, ability to add, update, and delete machines. 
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
            cur.execute(
                """
                SELECT r.run_name,
                       COUNT(*) AS lots_finished,
                       ROUND((r.end_time / 1440)::numeric, 2) AS days,
                       ROUND((COUNT(*) / (r.end_time / 1440))::numeric, 2) AS lots_per_day
                FROM simulation_run r
                JOIN process_event pe ON pe.run_id = r.run_id
                WHERE pe.step_id = 12
                GROUP BY r.run_name, r.end_time
                ORDER BY lots_per_day DESC;
                """
            )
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
            cur.execute(
                """
                SELECT m.machine_name, ROUND(SUM(si.state_end_time - si.state_start_time)::numeric, 1) AS busy_minutes
                FROM state_interval si
                JOIN machine m ON m.machine_id = si.machine_id
                WHERE si.state_code = 'BUSY'
                GROUP BY m.machine_name
                ORDER BY busy_minutes DESC;
                """
            )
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
            cur.execute(
                """
                SELECT m.machine_name,
                       ROUND(SUM(si.state_end_time - si.state_start_time)::numeric, 1) AS total_idle,
                       ROUND(MAX(si.state_end_time - si.state_start_time)::numeric, 1) AS longest_idle,
                       ROUND(AVG(si.state_end_time - si.state_start_time)::numeric, 1) AS average_idle
                FROM state_interval si
                JOIN machine m ON m.machine_id = si.machine_id
                WHERE si.state_code = 'IDLE'
                GROUP BY m.machine_name
                ORDER BY total_idle DESC;
                """
            )
            rows = cur.fetchall()
        conn.commit()

        print(f"\nMachine      Total idle   Longest idle   Average idle")
        for machine_name, total_idle, longest_idle, average_idle in rows:
            print(f"{machine_name:<12} {total_idle:<12} {longest_idle:<14} {average_idle}")
    except Exception as e:
        conn.rollback()
        print("Could not run report:", e)
# End of person 2 code


# Menu setup, implement here
# To add menu option: write a function above, then add a line here w/ number option, label, and function name
MENU = {
    "1": ("Add machine", add_machine),
    "2": ("Update machine", update_machine),
    "3": ("Delete machine", delete_machine),
    "4": ("Idle machines report", idle_machines_report),
    "5": ("Throughput per run report", throughput_report),
    "6": ("Q1: Machines under the most load", most_load),
    "7": ("Q2: Machines idle the longest", idle_longest),
}


def main():
    while True:
        print("\n=== Chip Manufacturing Database ===")
        for key, (label, _) in MENU.items():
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
