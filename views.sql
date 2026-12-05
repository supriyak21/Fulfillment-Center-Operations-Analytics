-- View 1: remove duplicate shipment records created by loader retries
CREATE OR REPLACE VIEW fc_ops.clean_shipments AS
WITH ranked_shipments AS (
    SELECT *,
           ROW_NUMBER() OVER (PARTITION BY shipment_id ORDER BY loaded_at_utc DESC) AS rn
    FROM fc_ops.raw_shipments
)
SELECT shipment_id, order_id, fc_id, carrier, units, ship_ts_utc,
       promised_delivery_date, actual_delivery_date, shipment_status, loaded_at_utc
FROM ranked_shipments
WHERE rn = 1;

-- View 2: local ship date, region, and on-time logic
-- is_eligible: shipment is due by the data's last day (2026-10-31)
-- is_on_time:  delivered on or before the promised date (lost = 0)
CREATE OR REPLACE VIEW fc_ops.shipments_enriched AS
SELECT s.*,
       f.region,
       CAST(at_timezone(with_timezone(s.ship_ts_utc, 'UTC'), f.timezone) AS DATE) AS ship_date,
       IF(s.promised_delivery_date <= DATE '2026-10-31', 1, 0) AS is_eligible,
       IF(s.actual_delivery_date <= s.promised_delivery_date, 1, 0) AS is_on_time
FROM fc_ops.clean_shipments s
JOIN fc_ops.raw_fulfillment_centers f ON s.fc_id = f.fc_id;
