import psycopg2

# db connection settings
# need to be changed for the individual user
DB_SETTINGS = {
    "host": "localhost",
    "port": 5432,
    "dbname": "chipdb", #this probably needs to be changed for however your local is set up
    "user": "postgres",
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


# Menu setup, implement here
# To add menu option: write a function above, then add a line here w/ number option, label, and function name
MENU = {
    "1": ("Add machine", add_machine),
    "2": ("Update machine", update_machine),
    "3": ("Delete machine", delete_machine),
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
