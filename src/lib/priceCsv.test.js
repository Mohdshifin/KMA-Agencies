import test from "node:test";
import assert from "node:assert/strict";
import { parseCsv, preparePriceImport, quoteCsv } from "./priceCsv.js";

const products = [
  { id: "one", product_code: "KMA-ONE", product_name: "Bucket, Large", price: 100 },
  { id: "two", product_code: "KMA-TWO", product_name: "Tub", price: 200 }
];

test("CSV parser handles quoted commas, escaped quotes, and CRLF", () => {
  assert.deepEqual(parseCsv('code,name\r\nA,"Large, blue"\r\nB,"A ""quoted"" name"'), [
    ["code", "name"],
    ["A", "Large, blue"],
    ["B", 'A "quoted" name']
  ]);
  assert.equal(quoteCsv('Large, "blue"'), '"Large, ""blue"""');
});

test("price import matches product codes and identifies changed rows only", () => {
  const result = preparePriceImport("product_code,product_name,price\r\nKMA-ONE,Ignored name,120\r\nKMA-TWO,Tub,200", products);
  assert.equal(result[0].product.id, "one");
  assert.equal(result[0].changed, true);
  assert.equal(result[0].newPrice, 120);
  assert.equal(result[1].changed, false);
});

test("price import rejects unknown, duplicate, negative, and over-precision entries", () => {
  const result = preparePriceImport("product_code,price\nMISSING,20\nKMA-ONE,-1\nKMA-TWO,3.555\nKMA-ONE,50", products);
  assert.equal(result[0].reason, "Unknown product code.");
  assert.equal(result[1].reason, "Price cannot be negative.");
  assert.match(result[2].reason, /valid price/);
  assert.equal(result[3].reason, "Duplicate product code in this file.");
});

test("price import requires a supported header and rejects malformed quoting", () => {
  assert.throws(() => preparePriceImport("code,value\nKMA-ONE,2", products), /Required CSV columns/);
  assert.throws(() => parseCsv('code,price\nA,"2'), /unclosed quoted field/);
});
