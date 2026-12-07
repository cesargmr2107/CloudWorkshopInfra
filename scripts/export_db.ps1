# Exports the workshop database to a bacpac in the Terraform storage account.
# Requires the Azure CLI and a prior "az login".
param(
    [string]$BacpacName = "db_setup_new.bacpac"
)

$password = az keyvault secret show --vault-name cw-common-kv --name db-secret --query value -o tsv
if ($LASTEXITCODE -ne 0) { throw "Could not read the DB password from Key Vault." }

$key = az storage account keys list -g cw-common-rg -n cwterraformbackend --query "[0].value" -o tsv
if ($LASTEXITCODE -ne 0) { throw "Could not read the storage account key." }

# az is a batch file: the literal quotes stop characters such as & or | in the
# password from being read as commands.
az sql db export --resource-group cw-data-rg --server cw-data-mssql-server --name cw-data-mssql-db --admin-user db-admin --admin-password "`"$password`"" --storage-key-type StorageAccessKey --storage-key $key --storage-uri "https://cwterraformbackend.blob.core.windows.net/mssql-setup/$BacpacName"
if ($LASTEXITCODE -ne 0) { throw "Database export failed." }
