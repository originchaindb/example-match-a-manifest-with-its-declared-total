# Match a manifest with its declared total

**Freight documentation** · [Watch the animated Workbench lesson](https://originchaindb.com/university/#3906) · [Market Store](https://originchaindb.com/university/animated/market-store/index.html#match-a-manifest-with-its-declared-total)

**Can a correct total hide two mistakes?** A freight desk checks the total number of parcels in a container. One missing item and one extra item can cancel each other in the summary.

Think of two labelled bags. Move one object between them. The container still weighs the same, yet both bags are wrong.

## Get the project

Use Python 3.12. The included sample is fictional. You can start with the offline preview without credentials.

```sh
git clone https://github.com/originchaindb/example-match-a-manifest-with-its-declared-total.git
cd example-match-a-manifest-with-its-declared-total
python3 -m venv .venv
source .venv/bin/activate
python run.py --check
```

On Windows activate the environment with `.venv\Scripts\Activate.ps1`. The preview uses SQLite in memory. For the actual OriginChainDB exercise, continue below.

## Sample data

The editable input is [sample.json](sample.json). Each row has a unique `id`.

| id | container | listed | actual |
| --- | --- | --- | --- |
| A | Red | 5 | 4 |
| B | Red | 3 | 4 |
| C | Blue | 2 | 2 |

## Connect OriginChainDB

1. Create or choose a **development** database in [OriginChainDB](https://originchaindb.com/). Open **Connect** and copy its complete HTTPS database URL. Use a database access token that can create, insert into and read the sample table. Leave production data out of the exercise.
2. In a Bash or Zsh terminal, install the [Python SDK](https://github.com/originchaindb/originchaindb-python) and set the connection for this session. Paste the token at the hidden prompt. Keep it out of files and source control.

```sh
python -m pip install -r requirements.txt
export OC_URL='https://replace-with-the-database-address-from-Connect'
printf 'Database token > '
read -rs OC_TOKEN
echo
export OC_TOKEN
python run.py --live --load --check
```

3. The first load creates `unishop.manifest` and inserts the sample. Rerun with `python run.py --live --check` to read it without loading again. If a load fails partway, inspect that table first and start the exercise in a fresh sandbox. The script never drops an existing table.
4. To follow along in Workbench instead, open SQL and run [workbench.sql](workbench.sql) one statement at a time. Skip CREATE and INSERT if the sample already exists.

## Read the results

### 1. Inspect the data

```sql
SELECT container, SUM(listed) AS planned, SUM(actual) AS found
FROM unishop.manifest
GROUP BY container
ORDER BY container;
```

Compare the totals by container. Red shows eight planned and eight found. Blue agrees too.

### 2. Answer the question

```sql
SELECT id, actual - listed AS drift
FROM unishop.manifest
WHERE actual <> listed
ORDER BY id;
```

Compare individual lines instead. A is short one and B has one extra. Both lines deserve a check.

```json
[
  {
    "id": "A",
    "drift": -1
  },
  {
    "id": "B",
    "drift": 1
  }
]
```

[expected.json](expected.json) contains both results captured on OriginChainDB. The check compares row values and counts without requiring a particular display order.


## Try a change

Start at the summary, then look at smaller units. Decide which level actually has to balance.

Edit a local copy of `sample.json` and run `python run.py`. Leave off `--check` when you change the input. For a new connected run, use a fresh development database. Clear the terminal variables when you finish with `unset OC_TOKEN OC_URL`.
