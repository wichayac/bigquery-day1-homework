import os
import sys
from dotenv import load_dotenv
from google.cloud import bigquery
from google.auth.exceptions import DefaultCredentialsError


def run_query(client: bigquery.Client, title: str, sql: str) -> None:
    print(f"\n=== {title} ===")
    query_job = client.query(sql)
    results = list(query_job.result())

    if not results:
        print("No rows returned.")
        return

    headers = list(results[0].keys())
    col_widths = [
        max(len(str(h)), *(len(str(row[h])) for row in results))
        for h in headers
    ]

    header_line = " | ".join(str(h).ljust(w) for h, w in zip(headers, col_widths))
    separator = "-+-".join("-" * w for w in col_widths)
    print(header_line)
    print(separator)

    for row in results:
        print(" | ".join(str(row[h]).ljust(w) for h, w in zip(headers, col_widths)))


def main() -> None:
    load_dotenv()

    project_id = os.getenv("GCP_PROJECT_ID")
    if not project_id:
        print("Error: กรุณาตั้งค่า GCP_PROJECT_ID ในไฟล์ .env ก่อนรันสคริปต์")
        sys.exit(1)

    # ลบ env เปล่าทิ้งกรณีไม่ได้ใช้ Service Account Key เพื่อ fallback ไปที่ ADC
    if not os.getenv("GOOGLE_APPLICATION_CREDENTIALS"):
        os.environ.pop("GOOGLE_APPLICATION_CREDENTIALS", None)

    try:
        client = bigquery.Client(project=project_id)
    except DefaultCredentialsError:
        print(
            "Error: ไม่พบสิทธิ์การเข้าถึง GCP\n"
            "รันคำสั่ง `gcloud auth application-default login` หรือกำหนด "
            "GOOGLE_APPLICATION_CREDENTIALS ใน .env"
        )
        sys.exit(1)

    q1_sql = f"""
        SELECT name, count
        FROM `{project_id}.babynames.names_2014`
        WHERE gender = 'F'
        ORDER BY count DESC
        LIMIT 10
    """

    q5_sql = """
        SELECT state, COUNT(*) AS total_records
        FROM `bigquery-public-data.samples.natality`
        WHERE state IS NOT NULL
        GROUP BY state
        ORDER BY total_records DESC
        LIMIT 10
    """

    run_query(client, "Q1: Top 10 Female Baby Names (2014)", q1_sql)
    run_query(client, "Q5: Top 10 US States by Natality Records", q5_sql)


if __name__ == "__main__":
    main()