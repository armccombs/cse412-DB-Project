# Reads the simulation CSV files and writes all the INSERT statements into data.sql
# Run it like this:
#   python3 make_data.py "path/to/Two-Stage Dataset"

import csv
import os
import sys

folder = sys.argv[1]
out = open("data.sql", "w")


# turns a python value into how it should look in SQL
def to_sql(v):
    if v is None:
        return "NULL"
    if v is True:
        return "TRUE"
    if type(v) == str:
        return "'" + v + "'"
    if type(v) == float:
        return str(round(v, 3))
    return str(v)


# writes one INSERT line to data.sql
def insert(table, columns, values):
    sql_values = []
    for v in values:
        sql_values.append(to_sql(v))
    out.write("INSERT INTO " + table + " (" + ", ".join(columns) + ") VALUES (" + ", ".join(sql_values) + ");\n")


# reads a csv file into a list of rows
def read_csv(path):
    rows = []
    f = open(path)
    for row in csv.DictReader(f):
        # the last line in every file is cut off, so skip it
        if row["tL"] != None:
            rows.append(row)
    f.close()
    return rows


# lots show up like "{Pb2} {Pb1} {Pb0} " so this turns that into ["Pb2", "Pb1", "Pb0"]
def get_lots(text):
    text = text.replace("{", "").replace("}", "")
    return text.split()


# which column the lots come in on and which columns they leave on,
# depends on the machine letter
def input_column(machine):
    if machine[0] in "ab":
        return "d_in"
    if machine[0] in "cd":
        return "i_in"
    return "l_in"


def output_columns(machine):
    if machine[0] in "ab":
        return ["i_2_out", "l_6_out"]
    if machine[0] in "cd":
        return ["l_3_out", "d_5_out"]
    return ["i_4_out", "s_7_out"]


# basic tables 
# these aren't in the csv files, they come from the dataset description

insert("state_type", ["state_code", "state_status"], ["IDLE", "idle"])
insert("state_type", ["state_code", "state_status"], ["SETUP", "auxiliary"])
insert("state_type", ["state_code", "state_status"], ["LOADING", "auxiliary"])
insert("state_type", ["state_code", "state_status"], ["BUSY", "productive"])
insert("state_type", ["state_code", "state_status"], ["UNLOADING", "auxiliary"])
insert("state_type", ["state_code", "state_status"], ["TRANSPORTING", "auxiliary"])

insert("fab", ["fab_id", "fab_name"], [1, "Cascade Mini-Fab"])

insert("machine_type", ["machine_type_id", "type_name", "type_capacity", "process_time"], [1, "Diffusion", 3, 225.0])
insert("machine_type", ["machine_type_id", "type_name", "type_capacity", "process_time"], [2, "Implantation", 3, 30.0])
insert("machine_type", ["machine_type_id", "type_name", "type_capacity", "process_time"], [3, "Lithography", 1, 55.0])

# each product gets one route, so route id = product id
insert("product", ["product_id", "product_name"], [1, "Pa"])
insert("product", ["product_id", "product_name"], [2, "Pb"])
insert("product", ["product_id", "product_name"], [3, "TW"])
insert("route", ["route_id", "product_id", "route_version"], [1, 1, "v1"])
insert("route", ["route_id", "product_id", "route_version"], [2, 2, "v1"])
insert("route", ["route_id", "product_id", "route_version"], [3, 3, "v1"])
product_id = {"Pa": 1, "Pb": 2, "TW": 3}

# machines ending in 1 are stage 1, ending in 2 are stage 2
machines = ["a1", "b1", "c1", "d1", "e1", "f1", "g1", "a2", "b2", "c2", "d2", "e2"]
machine_id = {}
for i in range(len(machines)):
    m = machines[i]
    machine_id[m] = i + 1
    if m[0] in "ab":
        type_id = 1
    elif m[0] in "cd":
        type_id = 2
    else:
        type_id = 3
    insert("machine", ["machine_id", "machine_name", "is_active", "machine_type_id", "fab_id"],
           [i + 1, m.upper(), True, type_id, 1])

# every route has 12 steps, 1-6 is stage 1 and 7-12 is stage 2
# in each stage: steps 1 and 5 are diffusion, 2 and 4 are implantation, 3 and 6 are lithography
step_types = [1, 2, 3, 2, 1, 3, 1, 2, 3, 2, 1, 3]
type_names = ["", "Diffusion", "Implantation", "Lithography"]
for route in [1, 2, 3]:
    for step in range(1, 13):
        t = step_types[step - 1]
        insert("process_step", ["route_id", "step_id", "step_name", "operation_type", "machine_type_id"],
               [route, step, "Step " + str(step), type_names[t], t])


# data from the csv files 

runs = sorted(os.listdir(folder))
run_id = 0
lot_id = 0
event_id = 0

for run in runs:
    run_id += 1
    insert("simulation_run", ["run_id", "run_name", "model_version"], [run_id, run, "DEVS-Suite"])

    # wafer lots: the first time a lot shows up at the stage 1 coordinator (ab1.csv)
    lot_ids = {}
    for row in read_csv(os.path.join(folder, run, "ab1.csv")):
        for lot in get_lots(row["g_1_in"]):
            if lot not in lot_ids:
                lot_id += 1
                lot_ids[lot] = lot_id
                insert("wafer_lot", ["lot_id", "run_id", "lot_code", "product_id", "release_time"],
                       [lot_id, run_id, lot, product_id[lot[:2]], float(row["tL"])])

    run_end = 0.0
    intervals = []  # each one is [machine, phase, start time]

    for m in machines:
        lots_inside = []
        entry_time = 0.0
        step = 0
        last_phase = ""

        for row in read_csv(os.path.join(folder, run, m + ".csv")):
            time = float(row["tL"])  # tL is the time the current phase started
            phase = row["Phase"]

            # busy_1, busy_2, etc all just count as busy for the state table
            if phase.startswith("busy"):
                short_phase = "busy"
            else:
                short_phase = phase

            # new phase means a new state interval
            if short_phase != last_phase:
                intervals.append([m, short_phase, time])
                last_phase = short_phase

            # lots coming into the machine
            arriving = get_lots(row[input_column(m)])
            if len(arriving) > 0:
                lots_inside = arriving
                entry_time = time

            # the number after busy_ is the step number
            if phase.startswith("busy_"):
                step = int(phase[5:])

            # lots leaving the machine, add one process_event for each lot
            for col in output_columns(m):
                if len(get_lots(row[col])) > 0:
                    stage = int(m[1])
                    step_id = (stage - 1) * 6 + step
                    for lot in lots_inside:
                        event_id += 1
                        insert("process_event",
                               ["event_id", "run_id", "machine_id", "lot_id", "route_id", "step_id",
                                "proc_entry_time", "proc_end_time"],
                               [event_id, run_id, machine_id[m], lot_ids[lot], product_id[lot[:2]], step_id,
                                entry_time, time])
                    if time > run_end:
                        run_end = time

    # now we know when the run finished
    out.write("UPDATE simulation_run SET end_time = " + to_sql(run_end) + " WHERE run_id = " + str(run_id) + ";\n")

    # an interval ends when the next one for the same machine starts,
    # and the last one for each machine ends when the run ends
    for i in range(len(intervals)):
        m = intervals[i][0]
        phase = intervals[i][1]
        start = intervals[i][2]
        end = run_end
        if i + 1 < len(intervals) and intervals[i + 1][0] == m:
            end = min(intervals[i + 1][2], run_end)
        # skip intervals that are basically 0 minutes long
        if end - start > 0.001:
            insert("state_interval", ["machine_id", "run_id", "state_code", "state_start_time", "state_end_time"],
                   [machine_id[m], run_id, phase.upper(), start, end])


# since we picked the ids ourselves, postgres's id counters are still at 1.
# this moves them up so inserting a new row without an id doesn't give a duplicate key error
id_columns = [["fab", "fab_id"], ["machine_type", "machine_type_id"], ["product", "product_id"],
              ["route", "route_id"], ["machine", "machine_id"], ["simulation_run", "run_id"],
              ["wafer_lot", "lot_id"], ["process_event", "event_id"], ["state_interval", "state_id"]]
for pair in id_columns:
    table = pair[0]
    col = pair[1]
    out.write("SELECT setval(pg_get_serial_sequence('" + table + "', '" + col + "'), (SELECT MAX(" + col + ") FROM " + table + "));\n")

out.close()
print("done, wrote data.sql")
