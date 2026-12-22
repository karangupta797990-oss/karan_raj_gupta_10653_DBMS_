# 4.2 Normalization: 1NF to BCNF

Table: R(Order_ID, Order_Date, Customer_ID, Customer_Name, Customer_City, Product_ID, Product_Name, Unit_Price, Quantity)

## Anomalies

- **Insertion:** a new product or customer cannot be stored until an order exists.
- **Deletion:** deleting a customer's only order also loses the customer's details.
- **Update:** changing a customer's city means changing many rows; missing one makes the data inconsistent.

## Functional dependencies

1. Order_ID → Order_Date, Customer_ID
2. Customer_ID → Customer_Name, Customer_City
3. Product_ID → Product_Name, Unit_Price
4. (Order_ID, Product_ID) → Quantity

Assumption: Unit_Price is a property of the product. If the price at the time of sale had to be kept, it would depend on (Order_ID, Product_ID) and be stored in Order_Item.

## Candidate key

Order_ID and Product_ID never appear on the right side of any dependency, so both must be in every key.

{Order_ID, Product_ID}+ = all nine attributes. Neither Order_ID+ nor Product_ID+ alone gives all attributes, so **{Order_ID, Product_ID}** is the only candidate key.

## Steps

**1NF.** All values are atomic with one product per row (no repeating product lists). Key: (Order_ID, Product_ID).

**2NF.** Remove partial dependencies on part of the key.
- Orders(**Order_ID**, Order_Date, Customer_ID, Customer_Name, Customer_City)
- Product(**Product_ID**, Product_Name, Unit_Price)
- Order_Item(**Order_ID**, **Product_ID**, Quantity)

**3NF.** Remove the transitive dependency Order_ID → Customer_ID → Customer_Name, Customer_City.
- Customer(**Customer_ID**, Customer_Name, Customer_City)
- Orders(**Order_ID**, Order_Date, Customer_ID → Customer)
- Product(**Product_ID**, Product_Name, Unit_Price)
- Order_Item(**Order_ID** → Orders, **Product_ID** → Product, Quantity)

**BCNF.** In every relation the determinant of each non-trivial dependency is a key, so the 3NF design is already in BCNF. No further decomposition is needed.

## Lossless join

Each split shares an attribute that is a key of one side:

| Split | Common attribute | Key of |
|---|---|---|
| Product from R | Product_ID | Product |
| Customer from the order data | Customer_ID | Customer |
| Orders from Order_Item | Order_ID | Orders |

The script confirms it: rejoining gives no missing and no spurious rows.

## Dependency preservation

Each of the four dependencies lies completely inside one relation, so all can be enforced by primary keys without joins.
