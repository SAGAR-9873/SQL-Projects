import pandas as pd
import numpy as np
from datetime import datetime

print("="*60)
print("DATA CLEANING PROCESS STARTED")
print("="*60)

# Load data
df = pd.read_csv('/home/harsh/Desktop/SQL/supply chain project /dynamic_supply_chain_logistics_dataset.csv')
print(f"\n1. LOADED DATA")
print(f"   Shape: {df.shape} (rows, columns)")
print(f"   Columns: {list(df.columns)}")

# ===== STEP 1: HANDLE TIMESTAMPS =====
print(f"\n2. CLEANING TIMESTAMPS")
df['timestamp'] = pd.to_datetime(df['timestamp'])
df['timestamp'] = df['timestamp'].dt.strftime('%Y-%m-%d %H:00:00')
print(f"   ✓ Standardized to YYYY-MM-DD HH:00:00")

# ===== STEP 2: ROUND COORDINATES TO 2 DECIMALS =====
print(f"\n3. CLEANING COORDINATES")
df['vehicle_gps_latitude'] = df['vehicle_gps_latitude'].round(2)
df['vehicle_gps_longitude'] = df['vehicle_gps_longitude'].round(2)
print(f"   ✓ Latitude rounded to 2 decimals")
print(f"   ✓ Longitude rounded to 2 decimals")
print(f"   ✓ Range check: Lat {df['vehicle_gps_latitude'].min()}-{df['vehicle_gps_latitude'].max()}")

# ===== STEP 3: ROUND RATE/DURATION COLUMNS TO 1 DECIMAL =====
print(f"\n4. CLEANING RATES & DURATIONS")
rate_columns = ['fuel_consumption_rate', 'loading_unloading_time', 'lead_time_days', 
                'iot_temperature', 'customs_clearance_time', 'delivery_time_deviation']
for col in rate_columns:
    df[col] = df[col].round(1)
print(f"   ✓ {len(rate_columns)} columns rounded to 1 decimal")

# ===== STEP 4: ROUND PROBABILITY/SCORE COLUMNS TO 2 DECIMALS =====
print(f"\n5. CLEANING PROBABILITY SCORES")
prob_columns = ['eta_variation_hours', 'weather_condition_severity', 'supplier_reliability_score',
                'driver_behavior_score', 'fatigue_monitoring_score', 'disruption_likelihood_score',
                'delay_probability']
for col in prob_columns:
    df[col] = df[col].round(2)
print(f"   ✓ {len(prob_columns)} columns rounded to 2 decimals")

# ===== STEP 5: CONVERT SCALE COLUMNS (1-10) TO INTEGERS =====
print(f"\n6. CONVERTING SCALES TO INTEGERS")
scale_columns = ['traffic_congestion_level', 'port_congestion_level']
for col in scale_columns:
    df[col] = df[col].round(0).astype(int)
print(f"   ✓ {len(scale_columns)} columns converted to integers")

# ===== STEP 6: CONVERT BINARY COLUMNS TO INTEGERS =====
print(f"\n7. CONVERTING BINARY COLUMNS")
binary_columns = ['handling_equipment_availability', 'order_fulfillment_status', 'cargo_condition_status']
for col in binary_columns:
    df[col] = df[col].round(0).astype(int)
print(f"   ✓ {len(binary_columns)} columns converted to 0/1")

# ===== STEP 7: CONVERT COUNT COLUMNS TO INTEGERS =====
print(f"\n8. CONVERTING COUNTS TO INTEGERS")
count_columns = ['warehouse_inventory_level', 'historical_demand']
for col in count_columns:
    df[col] = df[col].round(0).astype(int)
print(f"   ✓ {len(count_columns)} columns converted to integers")

# ===== STEP 8: ROUND CURRENCY TO 2 DECIMALS =====
print(f"\n9. CLEANING CURRENCY")
df['shipping_costs'] = df['shipping_costs'].round(2)
print(f"   ✓ Shipping costs rounded to 2 decimals")

# ===== STEP 9: ROUND ROUTE RISK TO 1 DECIMAL =====
print(f"\n10. CLEANING ROUTE RISK")
df['route_risk_level'] = df['route_risk_level'].round(1)
print(f"   ✓ Route risk rounded to 1 decimal")

# ===== VALIDATION: CHECK FOR PROBLEMS =====
print(f"\n11. VALIDATION CHECKS")

# Check for nulls
null_counts = df.isnull().sum()
null_columns = null_counts[null_counts > 0]
if len(null_columns) > 0:
    print(f"   ⚠ WARNING: NULL values found:")
    for col, count in null_columns.items():
        print(f"      {col}: {count} nulls ({count/len(df)*100:.1f}%)")
else:
    print(f"   ✓ No NULL values")

# Check for negative values where not expected
print(f"\n   Checking for invalid negative values:")
negative_checks = {
    'fuel_consumption_rate': (df['fuel_consumption_rate'] < 0).sum(),
    'eta_variation_hours': (df['eta_variation_hours'] < 0).sum(),
    'warehouse_inventory_level': (df['warehouse_inventory_level'] < 0).sum(),
    'loading_unloading_time': (df['loading_unloading_time'] < 0).sum(),
    'shipping_costs': (df['shipping_costs'] < 0).sum(),
    'lead_time_days': (df['lead_time_days'] < 0).sum(),
}
neg_found = False
for col, count in negative_checks.items():
    if count > 0:
        print(f"      ⚠ {col}: {count} negative values")
        neg_found = True
if not neg_found:
    print(f"      ✓ No invalid negatives found")

# Check range for probability columns
print(f"\n   Checking probability columns (should be 0.00-1.00):")
for col in prob_columns:
    min_val = df[col].min()
    max_val = df[col].max()
    if min_val < 0 or max_val > 1:
        print(f"      ⚠ {col}: range {min_val:.2f}-{max_val:.2f} (should be 0.00-1.00)")
    else:
        print(f"      ✓ {col}: range {min_val:.2f}-{max_val:.2f} OK")

# Check range for scale columns (1-10)
print(f"\n   Checking scale columns (should be 1-10):")
for col in ['traffic_congestion_level', 'port_congestion_level', 'route_risk_level']:
    min_val = df[col].min()
    max_val = df[col].max()
    if min_val < 1 or max_val > 10:
        print(f"      ⚠ {col}: range {min_val}-{max_val} (should be 1-10)")
    else:
        print(f"      ✓ {col}: range {min_val}-{max_val} OK")

# Check coordinates are in SoCal
print(f"\n   Checking coordinates (Southern California range):")
lat_min, lat_max = 30, 40
lon_min, lon_max = -125, -110
lat_out = ((df['vehicle_gps_latitude'] < lat_min) | (df['vehicle_gps_latitude'] > lat_max)).sum()
lon_out = ((df['vehicle_gps_longitude'] < lon_min) | (df['vehicle_gps_longitude'] > lon_max)).sum()
if lat_out > 0 or lon_out > 0:
    print(f"      ⚠ {lat_out} latitude + {lon_out} longitude values outside SoCal range")
else:
    print(f"      ✓ All coordinates within SoCal range")

# ===== SAVE CLEANED DATA =====
print(f"\n12. SAVING CLEANED DATA")
df.to_csv('sample_cleaned.csv', index=False)
print(f"   ✓ Saved to: sample_cleaned.csv")

# ===== SUMMARY =====
print(f"\n" + "="*60)
print(f"CLEANING COMPLETE")
print(f"="*60)
print(f"Original shape: (17000, 26)")
print(f"Final shape: {df.shape}")
print(f"\nFirst 5 rows of cleaned data:")
print(df.head())
print(f"\nData types after cleaning:")
print(df.dtypes)
print(f"\n✓ Ready for analysis!")