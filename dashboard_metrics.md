# Dashboard KPI definitions

- Product sales: sum of `price` for delivered orders; freight excluded.
- Freight charges: sum of `freight_value` for delivered orders.
- Delivered orders: distinct orders with `order_status = 'delivered'`.
- Average product value per delivered order: delivered product sales / delivered orders.
- Average delivery time: average calendar duration from purchase timestamp to customer delivery timestamp for delivered orders with valid dates.
- Late delivery rate: delivered orders where actual delivery date is later than estimated date / delivered orders with both dates present.
- Average review score: mean of all review records.
- Payment chart: all recorded payment rows, not only delivered orders.
- Review-versus-delivery comparison: review records linked to delivered orders with both delivery dates present.
- Seller late-rate chart: seller-order grain, with at least 100 seller-orders with valid delivery dates.
