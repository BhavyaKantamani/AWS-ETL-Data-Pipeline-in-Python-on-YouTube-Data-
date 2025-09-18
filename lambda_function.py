import json, os, io, urllib.parse, datetime
import boto3
import pandas as pd
import awswrangler as wr  # requires the AWS Data Wrangler layer

s3 = boto3.client("s3")

DEST_PATH = "s3://bigdata-youtube-cleansed-bhavya/projectyoutubedata-bhavya/cleansed_statistics_reference_data/"
GLUE_DB   = "db-youtube-cleansed"
GLUE_TBL  = "cleansed_statistics_reference_data_"  # name matches doc

def _safe_int(x):
    try:
        return int(x) if x not in (None, "") else None
    except Exception:
        return None

def _today():
    return datetime.datetime.utcnow().strftime("%Y-%m-%d")

def lambda_handler(event, context):
    for rec in event.get("Records", []):
        bucket = rec["s3"]["bucket"]["name"]
        key    = urllib.parse.unquote_plus(rec["s3"]["object"]["key"])

        obj = s3.get_object(Bucket=bucket, Key=key)
        payload = json.loads(obj["Body"].read())

        # Only process the categories list, per the doc
        kind = (payload.get("kind") or "").lower()
        if kind != "youtube#videocategorylistresponse":
            continue

        rows = []
        dt = _today()
        for it in payload.get("items", []):
            sn = it.get("snippet") or {}
            rows.append({
                "id": _safe_int(it.get("id")),              # <-- keep EXACT doc name
                "snippet_title": sn.get("title"),           # <-- keep EXACT doc name
                "channel_id": sn.get("channelId"),
                "assignable": (bool(sn.get("assignable"))
                               if sn.get("assignable") is not None else None),
                "ingest_dt": dt,
            })

        if not rows:
            continue

        df = pd.DataFrame(rows)

        # Enforce types so Athena sees BIGINT for id (per doc)
        dtype = {
            "id": "bigint",
            "snippet_title": "string",
            "channel_id": "string",
            "assignable": "boolean",
            "ingest_dt": "string",
        }

        # Write Parquet + register/overwrite in Glue Catalog
        wr.s3.to_parquet(
            df=df,
            path=DEST_PATH,
            dataset=True,
            mode="overwrite_partitions",   # safe to re-run day by day
            database=GLUE_DB,
            table=GLUE_TBL,
            dtype=dtype,
            partition_cols=["ingest_dt"],
        )

    return {"status": "ok"}
