from dagster import Definitions, load_assets_from_dbt_project, load_assets_from_dbt_manifest
from pathlib import Path

DBT_PROJECT = Path(__file__).joinpath("..", "..", "dbt_usecase").resolve()

dbt_assets = load_assets_from_dbt_project(
    project_dir=DBT_PROJECT,
    manifest_path=DBT_PROJECT / "target" / "manifest.json"
)
