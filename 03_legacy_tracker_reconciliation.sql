-- Reconcile the PHL1 Excel tracker (97.6%) with the dashboard (~89%)
-- by reversing one tracker rule at a time. Scope: PHL1, shipped Sep-Oct 2026.

-- 1. Reproduce the tracker: delivered only, +1 day grace, raw data
SELECT ROUND(100.0 * COUNT_IF(actual_delivery_date <= promised_delivery_date + INTERVAL '1' DAY) / COUNT(*), 1)
FROM fc_ops.raw_shipments
WHERE fc_id = 'PHL1' AND month(ship_ts_utc) IN (9, 10)
  AND shipment_status = 'DELIVERED';

-- 2. Remove the +1 day grace period
SELECT ROUND(100.0 * COUNT_IF(actual_delivery_date <= promised_delivery_date) / COUNT(*), 1)
FROM fc_ops.raw_shipments
WHERE fc_id = 'PHL1' AND month(ship_ts_utc) IN (9, 10)
  AND shipment_status = 'DELIVERED';

-- 3. Include lost and in-transit shipments
SELECT ROUND(100.0 * COUNT_IF(actual_delivery_date <= promised_delivery_date) / COUNT(*), 1)
FROM fc_ops.raw_shipments
WHERE fc_id = 'PHL1' AND month(ship_ts_utc) IN (9, 10);

-- 4. Duplicates in the tracker's source data
SELECT COUNT(*) AS rows_in_tracker, COUNT(DISTINCT shipment_id) AS real_shipments
FROM fc_ops.raw_shipments
WHERE fc_id = 'PHL1' AND month(ship_ts_utc) IN (9, 10);
