const express = require("express");
const axios = require("axios");

const app = express();

app.get("/search", async (req, res) => {
    const product = req.query.product;

    // Example data (replace with API calls)
    const prices = [
        { store: "Amazon", price: 999 },
        { store: "Best Buy", price: 979 },
        { store: "Walmart", price: 1025 },
        { store: "Target", price: 1000 }
    ];

    const total = prices.reduce((sum, item) => sum + item.price, 0);
    const average = total / prices.length;

    const lowest = prices.reduce((a, b) =>
        a.price < b.price ? a : b
    );

    const highest = prices.reduce((a, b) =>
        a.price > b.price ? a : b
    );

    res.json({
        product,
        average,
        lowest,
        highest,
        prices
    });
});

app.listen(3001, () => console.log("Server running"));
React Frontend
import { useState } from "react";

export default function Home() {
  const [product, setProduct] = useState("");
  const [data, setData] = useState(null);

  async function search() {
    const res = await fetch(
      `http://localhost:3001/search?product=${product}`
    );
    const json = await res.json();
    setData(json);
  }

  return (
    <div className="p-10">
      <h1 className="text-3xl font-bold">
        Price Checker
      </h1>

      <input
        value={product}
        onChange={(e) => setProduct(e.target.value)}
        placeholder="Search product..."
        className="border p-2 mt-4"
      />

      <button
        onClick={search}
        className="bg-blue-500 text-white px-4 py-2 ml-2"
      >
        Search
      </button>

      {data && (
        <div className="mt-8">
          <h2>{data.product}</h2>

          <p>Average Price: ${data.average.toFixed(2)}</p>

          <p>
            Lowest Price:
            {` ${data.lowest.store} ($${data.lowest.price})`}
          </p>

          <p>
            Highest Price:
            {` ${data.highest.store} ($${data.highest.price})`}
          </p>

          <h3 className="mt-4 font-bold">
            All Prices
          </h3>

          {data.prices.map((p) => (
            <div key={p.store}>
              {p.store}: ${p.price}
            </div>
          ))}
        </div>
      )}
    </div>
  );
}
