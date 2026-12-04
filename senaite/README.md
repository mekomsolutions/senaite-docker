# SENAITE Docker
<p align="left">
  <img src="readme/senaite_logo.png" width="200" title="SENAITE">
  <img src="readme/plus.png" width="50" title="Docker">
  <img src="readme/docker_logo.png" width="100" title="Docker">
</p>

Resources to build custom Docker image for SENAITE

Image is available on Docker Hub at
[mekomsolutions/senaite](https://hub.docker.com/r/mekomsolutions/openmrs/tags)

## Run the project

```
docker-compose up
```

### Environment variables

Additionally, the image will accept the following environment variable when run:

| Variable name                  | Default |                                    Description                                   |
|--------------------------------|---------|:--------------------------------------------------------------------------------:|
| `ADMIN_USER`                       |         | Name of the administrator user   
| `ADMIN_PASSWORD`                      |  | Password of the administrator  user name                        
| `SENAITE_SKIP_PDF` | `false` | Runtime flag for `senaite.skippdf`: `true` skips PDF generation; `false` keeps normal behavior |
| `SITE` |         | The 'site' name, eg, 'clinic1' |
| `ZODB_CACHE_SIZE` | `30000` | Number of objects kept in the ZODB cache per connection. Raising it (e.g. `100000`–`300000`) speeds up large SENAITE sites at the cost of RAM |
| `WSGI_THREADS` | `4` | Number of WSGI worker threads per instance (each thread holds its own ZODB cache) |
| `ZEO_CLIENT_CACHE_SIZE` | `128MB` | ZEO client cache size (only when `ZEO_ADDRESS` is set) |
| `BUILDOUT_SKIP_IF_UNCHANGED` | `false` | When `true`, skip re-running buildout at startup if `custom.cfg` has not changed since the last successful run. Faster restarts, but `plonesite` profiles are no longer re-applied on every restart |

### PostgreSQL 16

Both `senaite` and `senaite-sso` support PostgreSQL 16 through RelStorage
and psycopg2. For a PostgreSQL service named `postgresql`, configure the
application service with these settings.

```yaml
environment:
  SITE: senaite
  RELSTORAGE_ADAPTER_OPTIONS: "type postgresql,driver psycopg2,dsn host=postgresql dbname=senaite user=senaite"
  PGPASSWORD: "${SENAITE_DB_PASSWORD:?Set SENAITE_DB_PASSWORD}"
  RELSTORAGE_BLOB_DIR: /data/cache/relstorage-blobs
  RELSTORAGE_SHARED_BLOB_DIR: "false"
```

This example stores attachments in PostgreSQL and caches them locally. For an
existing deployment, preserve its blob settings. If Ozone explicitly selects
`driver pg8000`, change it to `driver psycopg2` for SCRAM authentication.
The entrypoint reads the adapter options when it first generates `custom.cfg`.
If you reuse that file, update its `[instance]` → `rel-storage` setting too.

RelStorage creates tables and functions in the `public` schema. For a fresh
installation, create the database with the SENAITE login as its owner. If
another role owns the database, connect to the **senaite database** as its
owner and grant the application role the required schema privileges.

```sql
GRANT USAGE, CREATE ON SCHEMA public TO senaite;
```

### Volumes

#### Config volume
`/data/importdata/senaite`: Place where to drop a initial data.tar.gz file to import data on first start.

#### Data volumes
`/data`: SENAITE data storage path
