# Analytics Entity Documentation

The `Analytics` entity provides dashboard metrics and business intelligence data.

## Schema Definition

### Analytics Object
| Property | Type | Description |
| :--- | :--- | :--- |
| `id` | `number` | Unique identifier. |
| `totalRevenue` | `number` | Total revenue across all time. |
| `totalShops` | `number` | Total number of shops. |
| `todaysRevenue` | `number` | Revenue for today. |
| `totalOrders` | `number` | Total number of orders. |
| `newCustomers` | `number` | New customers count. |
| `totalYearSaleByMonth` | `TotalYearSaleByMonth[]` | Monthly sales breakdown for the year. |

### TotalYearSaleByMonth Object
| Property | Type | Description |
| :--- | :--- | :--- |
| `total` | `number` | Sales total for the month. |
| `month` | `string` | Month name. |

---

## Sample Analytics Response

```json
{
  "totalRevenue": 250000.00,
  "totalShops": 50,
  "todaysRevenue": 5000.00,
  "totalOrders": 1200,
  "newCustomers": 35,
  "totalYearSaleByMonth": [
    {
      "total": 15000.00,
      "month": "January"
    },
    {
      "total": 18000.00,
      "month": "February"
    }
  ]
}
```

## Use Cases

- **Dashboard Overview**: Display key metrics
- **Performance Tracking**: Monitor revenue trends
- **Business Intelligence**: Analyze monthly sales patterns
