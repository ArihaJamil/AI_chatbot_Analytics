# How to Create the Three Diagrams

Three diagram source files live in this folder:

| Source file | Diagram | Final image name and location |
|---|---|---|
| `ER_Diagram.mmd` | Complete database ERD (all 6 tables) | `02_Documentation/ER_Diagram.png` |
| `Subscription_ER_Diagram.mmd` | users ↔ subscriptions only | `02_Documentation/Subscription_ER_Diagram.png` |
| `Data_Flow_Diagram.mmd` | Analytics data flow | `02_Documentation/Data_Flow_Diagram.png` |

The `.mmd` files are Mermaid diagram code. Two ways to turn them into PNG
images are described below, plus the recommended MySQL Workbench route for
the two ER diagrams.

> The PNGs in `02_Documentation/` were generated from the Mermaid sources.
> Method 1 below regenerates them from the live database.

> **Important:** run the SQL files in order (`01` → `02` → `03` → `04`)
> before reverse engineering, so the database matches the final schema
> (including both views).

---

## Method 1 (recommended for the ER diagrams): MySQL Workbench Reverse Engineer

### Step 1 — Open the Reverse Engineering wizard
1. Open **MySQL Workbench** and connect to your local MySQL server.
2. Menu: **Database → Reverse Engineer...** (shortcut `Ctrl + R`).
3. Choose your stored connection → **Next**.
4. Keep the default server options → **Next**.
5. In the schema list, select **`AI_Chatbot_Analytics`** → **Next**.
6. Wait for "Reverse engineering has completed" → **Next**.

### Step 2 — Choose what to import
7. On the object selection page:
   - **For `ER_Diagram.png`:** tick all **tables**, and untick the
     **views** (`user_conversation_summary`, `user_latest_subscription`,
     `user_active_subscription`, `subscription_analysis`) and stored procedures. An ERD should show
     real tables and foreign keys only.
   - **For `Subscription_ER_Diagram.png`:** repeat the whole wizard, but
     tick only the tables **`users`** and **`subscriptions`**, untick
     everything else.
8. Click **Execute**, then **Next**, then **Finish**.
   Workbench opens an EER diagram with your tables and the relationship
   lines already drawn from the real foreign keys.

### Step 3 — Tidy the layout
- Drag tables so lines do not cross. A tidy order for the full ERD:
  `users` (left), `conversations` (middle top), `prompts` (middle),
  `model_usage` (right), `feedback` (right top), `subscriptions` (bottom).
- Menu: **Arrange → Autolayout** if you want Workbench to arrange
  automatically, then drag to fine-tune.
- Click a relationship line to see the cardinality (1-to-many) in the
  Properties panel.

### Step 4 — Export as PNG
1. Menu: **File → Export → Export as PNG...**
2. Settings: zoom `1.0`–`2.0` (use `2.0` for sharp text), border `0`.
3. Save to the exact names and locations:
   - `02_Documentation/ER_Diagram.png`
   - `02_Documentation/Subscription_ER_Diagram.png`

*(Alternative export formats: File → Export → Export as SVG or PDF.)*

---

## Method 2 (for the data-flow diagram): mermaid.live

The data-flow diagram is **not** an ER diagram, so Workbench is not the
right tool. Use the free online Mermaid editor instead:

1. Open <https://mermaid.live> in a browser.
2. Open `Data_Flow_Diagram.mmd` in any text editor, copy **all** its code,
   and paste it into the editor panel on mermaid.live.
3. The diagram renders immediately in the preview panel.
4. Click **Actions → PNG** (download button) and save as:
   `02_Documentation/Data_Flow_Diagram.png`

You can also paste `ER_Diagram.mmd` and `Subscription_ER_Diagram.mmd`
into mermaid.live to quickly verify the relationships, but for the final
report prefer the Workbench export (it shows MySQL Workbench's own
notation, which matches your database exactly).

---

## Checklist before adding images to the documentation

- [ ] `ER_Diagram.png` shows **all six tables** — including `subscriptions`
- [ ] Every relationship line starts at a PK and ends at the matching FK
- [ ] Cardinality is one-to-many (`||--o{`)
- [ ] Column text is readable when the image is viewed at 100% zoom
- [ ] No relationship is shown that does not exist in the actual schema
- [ ] The three PNG files are inside `02_Documentation/`
