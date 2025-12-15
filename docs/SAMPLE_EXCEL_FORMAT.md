# Sample Excel File Format

This document describes the required format for importing product data into the Defect Analyzer app.

## Required Columns

Your Excel file (.xlsx) must contain the following columns (order doesn't matter):

| Column Name | Type | Description | Example |
|------------|------|-------------|---------|
| brand | Text | Product brand name | "Samsung", "LG", "Artel" |
| category | Text | Product category | "TV", "Refrigerator", "Washing Machine" |
| product_name | Text | Full product name | "Smart TV 55 inch", "Side by Side Refrigerator" |
| size | Text | Product size/model | "55\"", "600L", "Model X100" |
| defect_qty | Number | Number of defective items | 5, 10, 25 |

## Alternative Column Names

The app also recognizes these alternative column names:

- **brand**: brand, брэнд
- **category**: category, категория
- **product_name**: product_name, product name, название, mahsulot
- **size**: size, o'lcham, размер
- **defect_qty**: defect_qty, defect qty, nuqson, дефект

## Sample Data

Here's an example of what your Excel file should look like:

| brand | category | product_name | size | defect_qty |
|-------|----------|--------------|------|------------|
| Samsung | TV | Smart TV | 55" | 10 |
| Samsung | TV | Smart TV | 55" | 5 |
| LG | Refrigerator | Side by Side | 600L | 3 |
| Artel | Washing Machine | Front Load | 8kg | 7 |
| Samsung | TV | QLED TV | 65" | 2 |

## Important Notes

1. **Grouping**: Products with the same brand, category, product_name, and size will be automatically grouped together
   - In the example above, the two Samsung Smart TV 55" entries will be combined into one product with defect_qty = 15

2. **Header Row**: The first row must contain column headers

3. **Empty Rows**: Empty rows are automatically skipped

4. **File Format**: Only .xlsx files are supported (not .xls)

5. **Large Files**: The app can handle 2000-2500 rows efficiently

6. **Numbers**: defect_qty must be a number (integers only)

## Creating a Test File

To create a test file:

1. Open Microsoft Excel, Google Sheets, or LibreOffice Calc
2. Create columns as shown above
3. Add at least a few sample products
4. Save as .xlsx format
5. Transfer to your Android device
6. Import using the app

## Common Issues

### Import Fails with "Missing required columns"

- Check that your first row contains the exact column names
- Column names are case-insensitive but must match one of the recognized names

### Some Products Not Imported

- Check for empty rows in your data
- Verify defect_qty contains valid numbers
- Ensure no required fields are empty

### Products Not Grouped Correctly

- Verify brand, category, product_name, and size are exactly the same
- Check for extra spaces or different spellings
- Case matters: "Samsung" ≠ "samsung"

## Export Format

When you export data from the app, it creates an Excel file with these columns:

| brand | category | product_name | size | defect_qty | defect_name | qty | tuzatib bo'ladi | tuzatib bo'lmaydi |
|-------|----------|--------------|------|------------|-------------|-----|----------------|-------------------|

The export uses a grouped format where:
- First row of each product shows all product info and totals
- Subsequent rows show individual defects (product info columns are empty)
- This makes it easy to read in Excel with merged cell visualization

## Tips for Best Results

1. **Consistent Naming**: Use the same spelling and capitalization for similar products
2. **Clean Data**: Remove extra spaces, special characters if possible
3. **Organize**: Sort by brand/category before importing for easier verification
4. **Test Small**: Test with a small file (10-20 rows) first before importing large datasets
5. **Backup**: Keep a backup of your original Excel file before importing
