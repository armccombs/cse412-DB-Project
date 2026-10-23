"""
CSE 412 Phase 2, Part 2: Data Loading Script
Loads chip manufacturing simulation data from CSV files into PostgreSQL

Usage:
    python Part2-Data-Loading-Script.py --dataset-path /path/to/Two-Stage\ Dataset
"""

import os
import csv
import psycopg2
import argparse
from pathlib import Path
from datetime import datetime

# Database connection parameters (update as needed)
DB_CONFIG = {
    'host': 'localhost',
    'database': 'samuelkim',
    'user': 'samuelkim',
    'password': '',  # Set if needed
    'port': 5432
}

# Machine IDs expected in dataset
MACHINES = ['a1', 'a2', 'b1', 'b2', 'c1', 'c2', 'd1', 'd2', 'e1', 'e2', 'f1', 'g1']

# Transducer IDs expected in dataset
TRANSDUCERS = ['tri1', 'tri2', 'trl1', 'trl2', 'trd1', 'trd2', 'tr']

def connect_db():
    """Establish PostgreSQL connection"""
    try:
        conn = psycopg2.connect(**DB_CONFIG)
        return conn
    except Exception as e:
        print(f"Failed to connect to database: {e}")
        exit(1)

def insert_simulation_run(conn, run_name):
    """Insert simulation run and return run_id"""
    cursor = conn.cursor()
    try:
        cursor.execute(
            "INSERT INTO simulation_run (run_name) VALUES (%s) RETURNING run_id;",
            (run_name,)
        )
        run_id = cursor.fetchone()[0]
        conn.commit()
        print(f"✓ Inserted simulation run: {run_name} (run_id: {run_id})")
        return run_id
    except psycopg2.IntegrityError:
        conn.rollback()
        cursor.execute(
            "SELECT run_id FROM simulation_run WHERE run_name = %s;",
            (run_name,)
        )
        run_id = cursor.fetchone()[0]
        print(f"⚠ Simulation run already exists: {run_name} (run_id: {run_id})")
        return run_id
    finally:
        cursor.close()

def load_machine_data(conn, run_id, machine_id, csv_file):
    """Load machine observation data from CSV"""
    cursor = conn.cursor()
    
    try:
        with open(csv_file, 'r') as f:
            reader = csv.DictReader(f)
            
            rows_loaded = 0
            for row in reader:
                # Skip rows with empty simulation time
                if not row.get('').strip():
                    continue
                
                simulation_time = float(row.get('', 0))
                
                # Prepare data for insertion
                values = (
                    run_id, machine_id, simulation_time,
                    row.get('d_in', '').strip() or None,
                    row.get('l_6_out', '').strip() or None,
                    row.get('i_2_out', '').strip() or None,
                    row.get('machineReady', '').strip() or None,
                    row.get('Phase', '').strip() or None,
                    float(row.get('Sigma', 0)) if row.get('Sigma', '').strip() else None,
                    float(row.get('loadTime', 0)) if row.get('loadTime', '').strip() else None,
                    float(row.get('unloadTime', 0)) if row.get('unloadTime', '').strip() else None,
                    float(row.get('transportTime', 0)) if row.get('transportTime', '').strip() else None,
                    float(row.get('processingTime1', 0)) if row.get('processingTime1', '').strip() else None,
                    float(row.get('processingTime5', 0)) if row.get('processingTime5', '').strip() else None,
                    float(row.get('step5', 0)) if row.get('step5', '').strip() else None,
                    float(row.get('step1', 0)) if row.get('step1', '').strip() else None,
                    float(row.get('tL', 0)) if row.get('tL', '').strip() else None,
                    float(row.get('tN', 0)) if row.get('tN', '').strip() else None,
                )
                
                cursor.execute("""
                    INSERT INTO machine_observation 
                    (run_id, machine_id, simulation_time, d_in, l_6_out, i_2_out, 
                     machine_ready, phase, sigma, load_time, unload_time, transport_time,
                     processing_time_1, processing_time_5, step_5, step_1, tl, tn)
                    VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s)
                """, values)
                
                rows_loaded += 1
                
                # Batch commit every 1000 rows for performance
                if rows_loaded % 1000 == 0:
                    conn.commit()
                    print(f"  ↳ Loaded {rows_loaded} observations for machine {machine_id}")
            
            conn.commit()
            print(f"✓ Loaded {rows_loaded} observations for machine {machine_id}")
            
    except FileNotFoundError:
        print(f"✗ File not found: {csv_file}")
    except Exception as e:
        conn.rollback()
        print(f"✗ Error loading {machine_id} data: {e}")
    finally:
        cursor.close()

def load_transducer_data(conn, run_id, transducer_name, csv_file):
    """Load transducer reading data from CSV"""
    cursor = conn.cursor()
    
    try:
        # Get transducer ID
        cursor.execute(
            "SELECT transducer_id FROM transducer WHERE transducer_name = %s;",
            (transducer_name,)
        )
        result = cursor.fetchone()
        if not result:
            print(f"✗ Transducer not found: {transducer_name}")
            return
        
        transducer_id = result[0]
        
        with open(csv_file, 'r') as f:
            reader = csv.DictReader(f)
            
            rows_loaded = 0
            for row in reader:
                # Skip rows with empty simulation time
                if not row.get('').strip():
                    continue
                
                simulation_time = float(row.get('', 0))
                
                # Prepare data for insertion (only non-null/non-zero values)
                values = (
                    run_id, transducer_id, simulation_time,
                    float(row.get('solvedD', 0)) if row.get('solvedD', '').strip() else None,
                    float(row.get('solvedC', 0)) if row.get('solvedC', '').strip() else None,
                    float(row.get('solvedCoo', 0)) if row.get('solvedCoo', '').strip() else None,
                    float(row.get('arivC', 0)) if row.get('arivC', '').strip() else None,
                    float(row.get('arivCoo2', 0)) if row.get('arivCoo2', '').strip() else None,
                    float(row.get('arivD', 0)) if row.get('arivD', '').strip() else None,
                    float(row.get('arivCoo4', 0)) if row.get('arivCoo4', '').strip() else None,
                    float(row.get('ThruputCoo2', 0)) if row.get('ThruputCoo2', '').strip() else None,
                    float(row.get('ThruputC', 0)) if row.get('ThruputC', '').strip() else None,
                    float(row.get('ThruputD', 0)) if row.get('ThruputD', '').strip() else None,
                    float(row.get('ThruputCoo4', 0)) if row.get('ThruputCoo4', '').strip() else None,
                    float(row.get('TurnAroundCoo2', 0)) if row.get('TurnAroundCoo2', '').strip() else None,
                    float(row.get('TurnAroundC', 0)) if row.get('TurnAroundC', '').strip() else None,
                    float(row.get('TurnAroundD', 0)) if row.get('TurnAroundD', '').strip() else None,
                    float(row.get('TurnAroundCoo4', 0)) if row.get('TurnAroundCoo4', '').strip() else None,
                    row.get('Phase', '').strip() or None,
                    float(row.get('Sigma', 0)) if row.get('Sigma', '').strip() else None,
                    float(row.get('compute_TA_C', 0)) if row.get('compute_TA_C', '').strip() else None,
                    float(row.get('compute_TA_D', 0)) if row.get('compute_TA_D', '').strip() else None,
                    float(row.get('compute_TA_coo4', 0)) if row.get('compute_TA_coo4', '').strip() else None,
                    float(row.get('compute_TA_coo2', 0)) if row.get('compute_TA_coo2', '').strip() else None,
                    float(row.get('compute_Thru_C', 0)) if row.get('compute_Thru_C', '').strip() else None,
                    float(row.get('compute_Thru_D', 0)) if row.get('compute_Thru_D', '').strip() else None,
                    float(row.get('compute_Thru_coo2', 0)) if row.get('compute_Thru_coo2', '').strip() else None,
                    float(row.get('compute_Thru_coo4', 0)) if row.get('compute_Thru_coo4', '').strip() else None,
                    float(row.get('tL', 0)) if row.get('tL', '').strip() else None,
                    float(row.get('tN', 0)) if row.get('tN', '').strip() else None,
                )
                
                cursor.execute("""
                    INSERT INTO transducer_reading 
                    (run_id, transducer_id, simulation_time, solved_d, solved_c, solved_coo,
                     ariv_c, ariv_coo_2, ariv_d, ariv_coo_4,
                     thruput_coo_2, thruput_c, thruput_d, thruput_coo_4,
                     turn_around_coo_2, turn_around_c, turn_around_d, turn_around_coo_4,
                     phase, sigma, compute_ta_c, compute_ta_d, compute_ta_coo_4, compute_ta_coo_2,
                     compute_thru_c, compute_thru_d, compute_thru_coo_2, compute_thru_coo_4, tl, tn)
                    VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s)
                """, values)
                
                rows_loaded += 1
                
                # Batch commit every 1000 rows
                if rows_loaded % 1000 == 0:
                    conn.commit()
                    print(f"  ↳ Loaded {rows_loaded} readings for transducer {transducer_name}")
            
            conn.commit()
            print(f"✓ Loaded {rows_loaded} readings for transducer {transducer_name}")
            
    except FileNotFoundError:
        print(f"✗ File not found: {csv_file}")
    except Exception as e:
        conn.rollback()
        print(f"✗ Error loading {transducer_name} data: {e}")
    finally:
        cursor.close()

def load_simulation_run(conn, run_path):
    """Load all data for a single simulation run"""
    run_name = os.path.basename(run_path)
    print(f"\n📂 Loading simulation run: {run_name}")
    
    run_id = insert_simulation_run(conn, run_name)
    
    # Load machine data
    print(f"  Loading machines...")
    for machine_id in MACHINES:
        csv_file = os.path.join(run_path, f"{machine_id}.csv")
        if os.path.exists(csv_file):
            load_machine_data(conn, run_id, machine_id, csv_file)
    
    # Load transducer data
    print(f"  Loading transducers...")
    for transducer_name in TRANSDUCERS:
        csv_file = os.path.join(run_path, f"{transducer_name}.csv")
        if os.path.exists(csv_file):
            load_transducer_data(conn, run_id, transducer_name, csv_file)

def main():
    parser = argparse.ArgumentParser(description='Load chip manufacturing simulation data into PostgreSQL')
    parser.add_argument('--dataset-path', required=True, help='Path to Two-Stage Dataset folder')
    parser.add_argument('--run', help='Load specific run only (e.g., 3-3-0-256)')
    args = parser.parse_args()
    
    dataset_path = args.dataset_path
    
    if not os.path.exists(dataset_path):
        print(f"✗ Dataset path not found: {dataset_path}")
        exit(1)
    
    conn = connect_db()
    
    try:
        if args.run:
            # Load single run
            run_path = os.path.join(dataset_path, args.run)
            if os.path.exists(run_path):
                load_simulation_run(conn, run_path)
            else:
                print(f"✗ Run not found: {args.run}")
        else:
            # Load all runs
            runs = [d for d in os.listdir(dataset_path) if os.path.isdir(os.path.join(dataset_path, d))]
            print(f"Found {len(runs)} simulation runs")
            
            for run_folder in sorted(runs)[:3]:  # Load first 3 runs by default (limit for testing)
                run_path = os.path.join(dataset_path, run_folder)
                load_simulation_run(conn, run_path)
        
        print(f"\n✅ Data loading complete!")
        
    finally:
        conn.close()

if __name__ == '__main__':
    main()
