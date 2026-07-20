# Brand Clustering

Finding which brands get bought together more than chance would
predict, so a fashion e-commerce site can promote a related brand to
someone who's already shown interest in one - a Myntra-style business.
Uses fully synthetic data.

## The pipeline

1. **SQL** collapses line-item data down to which brands appeared in
   each order, and computes raw co-occurrence counts as a first look.
2. **One-hot encoding** turns that into an order × brand matrix (36
   brands, 31,500 orders).
3. **Logistic regression**, one model per brand, predicts that brand's
   presence in an order from every other brand's presence. The learned
   coefficients control for each brand's own popularity - unlike raw
   co-occurrence counts, which are dominated by whichever brands just
   happen to be high-volume.
4. **K-Means** clusters brands on their resulting affinity profiles,
   grouping brands with similar co-purchase relationships together.
5. The clusters become the basis for a **recommendation**: if a
   customer is browsing Brand A, promote the highest-affinity brands
   from A's cluster.

## What's in here

- `myntra_raw_transactions_100k.csv` - same raw transaction data as
  the basket size project (100,000 product-line records).
- `sql_brand_extraction.sql` - collapses line items to order-brand
  presence and computes raw co-occurrence counts.
- `brand_clustering.ipynb` - the full pipeline, already run: one-hot
  encoding, logistic regression per brand, clustering, and example
  recommendations.
- `brand_affinity_matrix.csv` - the 36×36 learned affinity score
  between every brand pair.
- `brand_clusters.csv` - final cluster assignment for each brand.
- `dashboard.html` - interactive: browse the five clusters, or pick
  any brand to see its top recommended cross-sell brands with live
  affinity scores. Open directly in a browser, no setup needed.

## Results

Clustering produced five clean, internally consistent groups - brands
within a cluster read like an actual shared customer style (one group
leans toward classic/formal pieces, another toward sport/casual, and
so on), not a random mix. Example: browsing Nike surfaces Mango, Biba,
United Colors, and Van Heusen as the strongest cross-sell candidates -
brands with no obvious surface-level connection to Nike, but a real,
learned co-purchase relationship in the data.

## Note on the data

This project uses synthetic data modeled on how a fashion e-commerce
business like Myntra actually operates - real brand names and category
structure, with realistic customer-preference patterns built in so
brands genuinely do (or don't) get bought together, rather than being
assigned at random.

## How To Run

```bash
pip install pandas numpy scikit-learn
jupyter notebook brand_clustering.ipynb
```
