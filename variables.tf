variable "kusto_clusters" {
  description = <<EOT
Map of kusto_clusters, attributes below
Required:
    - location
    - name
    - resource_group_name
    - sku (block):
        - capacity (optional)
        - name (required)
Optional:
    - allowed_fqdns
    - allowed_ip_ranges
    - auto_stop_enabled
    - disk_encryption_enabled
    - double_encryption_enabled
    - outbound_network_access_restricted
    - public_ip_type
    - public_network_access_enabled
    - purge_enabled
    - streaming_ingestion_enabled
    - tags
    - trusted_external_tenants
    - zones
    - identity (block):
        - identity_ids (optional)
        - type (required)
    - language_extension (block):
        - image (required)
        - name (required)
    - optimized_auto_scale (block):
        - maximum_instances (required)
        - minimum_instances (required)
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
        - update (optional)
EOT

  type = map(object({
    location                           = string
    name                               = string
    resource_group_name                = string
    allowed_fqdns                      = optional(list(string))
    allowed_ip_ranges                  = optional(list(string))
    auto_stop_enabled                  = optional(bool)
    disk_encryption_enabled            = optional(bool)
    double_encryption_enabled          = optional(bool)
    outbound_network_access_restricted = optional(bool)
    public_ip_type                     = optional(string)
    public_network_access_enabled      = optional(bool)
    purge_enabled                      = optional(bool)
    streaming_ingestion_enabled        = optional(bool)
    tags                               = optional(map(string))
    trusted_external_tenants           = optional(list(string))
    zones                              = optional(set(string))
    sku = object({
      capacity = optional(number)
      name     = string
    })
    identity = optional(object({
      identity_ids = optional(set(string))
      type         = string
    }))
    language_extension = optional(list(object({
      image = string
      name  = string
    })))
    optimized_auto_scale = optional(object({
      maximum_instances = number
      minimum_instances = number
    }))
    timeouts = optional(object({
      create = optional(string)
      delete = optional(string)
      read   = optional(string)
      update = optional(string)
    }))
  }))
  validation {
    condition = alltrue([
      for k, v in var.kusto_clusters : (
        (can(regex("^[a-z][a-z0-9\\-]+$", v.name))) && (length(v.name) >= 4 && length(v.name) <= 22)
      )
    ])
    error_message = "all of: must begin with a letter and may only contain alphanumeric characters; must be between 4 and 22 characters"
  }
  validation {
    condition = alltrue([
      for k, v in var.kusto_clusters : (
        length(v.resource_group_name) <= 90
      )
    ])
    error_message = "[from resourcegroups.ValidateName: invalid when len(value) > 90]"
  }
  validation {
    condition = alltrue([
      for k, v in var.kusto_clusters : (
        !endswith(v.resource_group_name, ".")
      )
    ])
    error_message = "[from resourcegroups.ValidateName: must not end with \".\"]"
  }
  validation {
    condition = alltrue([
      for k, v in var.kusto_clusters : (
        length(v.resource_group_name) != 0
      )
    ])
    error_message = "[from resourcegroups.ValidateName: invalid when len(value) == 0]"
  }
  validation {
    condition = alltrue([
      for k, v in var.kusto_clusters : (
        can(regex("^[-\\w._()]+$", v.resource_group_name))
      )
    ])
    error_message = "[from resourcegroups.ValidateName: must match ^[-\\w._()]+$]"
  }
  validation {
    condition = alltrue([
      for k, v in var.kusto_clusters : (
        length(trimspace(v.location)) > 0
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.kusto_clusters : (
        v.identity == null || (contains(["UserAssigned", "SystemAssigned", "SystemAssigned, UserAssigned"], v.identity.type))
      )
    ])
    error_message = "must be one of: \"UserAssigned\", \"SystemAssigned\", \"SystemAssigned, UserAssigned\""
  }
  validation {
    condition = alltrue([
      for k, v in var.kusto_clusters : (
        v.identity == null || (v.identity.identity_ids == null || (alltrue([for x in v.identity.identity_ids : can(regex("^(/[^/]+/[^/]+)+$", x))])))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.kusto_clusters : (
        contains(["Dev(No SLA)_Standard_D11_v2", "Dev(No SLA)_Standard_E2a_v4", "Standard_D14_v2", "Standard_D11_v2", "Standard_D16d_v5", "Standard_D13_v2", "Standard_D12_v2", "Standard_DS14_v2+4TB_PS", "Standard_DS14_v2+3TB_PS", "Standard_DS13_v2+1TB_PS", "Standard_DS13_v2+2TB_PS", "Standard_D32d_v5", "Standard_D32d_v4", "Standard_EC8ads_v5", "Standard_EC8as_v5+1TB_PS", "Standard_EC8as_v5+2TB_PS", "Standard_EC16ads_v5", "Standard_EC16as_v5+4TB_PS", "Standard_EC16as_v5+3TB_PS", "Standard_E80ids_v4", "Standard_E8a_v4", "Standard_E8ads_v5", "Standard_E8as_v5+1TB_PS", "Standard_E8as_v5+2TB_PS", "Standard_E8as_v4+1TB_PS", "Standard_E8as_v4+2TB_PS", "Standard_E8d_v5", "Standard_E8d_v4", "Standard_E8s_v5+1TB_PS", "Standard_E8s_v5+2TB_PS", "Standard_E8s_v4+1TB_PS", "Standard_E8s_v4+2TB_PS", "Standard_E4a_v4", "Standard_E4ads_v5", "Standard_E4d_v5", "Standard_E4d_v4", "Standard_E16a_v4", "Standard_E16ads_v5", "Standard_E16as_v5+4TB_PS", "Standard_E16as_v5+3TB_PS", "Standard_E16as_v4+4TB_PS", "Standard_E16as_v4+3TB_PS", "Standard_E16d_v5", "Standard_E16d_v4", "Standard_E16s_v5+4TB_PS", "Standard_E16s_v5+3TB_PS", "Standard_E16s_v4+4TB_PS", "Standard_E16s_v4+3TB_PS", "Standard_E64i_v3", "Standard_E2a_v4", "Standard_E2ads_v5", "Standard_E2d_v5", "Standard_E2d_v4", "Standard_L8as_v3", "Standard_L8s", "Standard_L8s_v3", "Standard_L8s_v2", "Standard_L4s", "Standard_L16as_v3", "Standard_L16s", "Standard_L16s_v3", "Standard_L16s_v2", "Standard_L32as_v3", "Standard_L32s_v3"], v.sku.name)
      )
    ])
    error_message = "must be one of: \"Dev(No SLA)_Standard_D11_v2\", \"Dev(No SLA)_Standard_E2a_v4\", \"Standard_D14_v2\", \"Standard_D11_v2\", \"Standard_D16d_v5\", \"Standard_D13_v2\", \"Standard_D12_v2\", \"Standard_DS14_v2+4TB_PS\", \"Standard_DS14_v2+3TB_PS\", \"Standard_DS13_v2+1TB_PS\", \"Standard_DS13_v2+2TB_PS\", \"Standard_D32d_v5\", \"Standard_D32d_v4\", \"Standard_EC8ads_v5\", \"Standard_EC8as_v5+1TB_PS\", \"Standard_EC8as_v5+2TB_PS\", \"Standard_EC16ads_v5\", \"Standard_EC16as_v5+4TB_PS\", \"Standard_EC16as_v5+3TB_PS\", \"Standard_E80ids_v4\", \"Standard_E8a_v4\", \"Standard_E8ads_v5\", \"Standard_E8as_v5+1TB_PS\", \"Standard_E8as_v5+2TB_PS\", \"Standard_E8as_v4+1TB_PS\", \"Standard_E8as_v4+2TB_PS\", \"Standard_E8d_v5\", \"Standard_E8d_v4\", \"Standard_E8s_v5+1TB_PS\", \"Standard_E8s_v5+2TB_PS\", \"Standard_E8s_v4+1TB_PS\", \"Standard_E8s_v4+2TB_PS\", \"Standard_E4a_v4\", \"Standard_E4ads_v5\", \"Standard_E4d_v5\", \"Standard_E4d_v4\", \"Standard_E16a_v4\", \"Standard_E16ads_v5\", \"Standard_E16as_v5+4TB_PS\", \"Standard_E16as_v5+3TB_PS\", \"Standard_E16as_v4+4TB_PS\", \"Standard_E16as_v4+3TB_PS\", \"Standard_E16d_v5\", \"Standard_E16d_v4\", \"Standard_E16s_v5+4TB_PS\", \"Standard_E16s_v5+3TB_PS\", \"Standard_E16s_v4+4TB_PS\", \"Standard_E16s_v4+3TB_PS\", \"Standard_E64i_v3\", \"Standard_E2a_v4\", \"Standard_E2ads_v5\", \"Standard_E2d_v5\", \"Standard_E2d_v4\", \"Standard_L8as_v3\", \"Standard_L8s\", \"Standard_L8s_v3\", \"Standard_L8s_v2\", \"Standard_L4s\", \"Standard_L16as_v3\", \"Standard_L16s\", \"Standard_L16s_v3\", \"Standard_L16s_v2\", \"Standard_L32as_v3\", \"Standard_L32s_v3\""
  }
  validation {
    condition = alltrue([
      for k, v in var.kusto_clusters : (
        v.sku.capacity == null || (v.sku.capacity >= 1 && v.sku.capacity <= 1000)
      )
    ])
    error_message = "must be between 1 and 1000"
  }
  validation {
    condition = alltrue([
      for k, v in var.kusto_clusters : (
        v.allowed_fqdns == null || (alltrue([for x in v.allowed_fqdns : length(x) > 0]))
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.kusto_clusters : (
        v.allowed_ip_ranges == null || (alltrue([for x in v.allowed_ip_ranges : length(x) > 0]))
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.kusto_clusters : (
        v.optimized_auto_scale == null || (v.optimized_auto_scale.minimum_instances >= 0 && v.optimized_auto_scale.minimum_instances <= 1000)
      )
    ])
    error_message = "must be between 0 and 1000"
  }
  validation {
    condition = alltrue([
      for k, v in var.kusto_clusters : (
        v.optimized_auto_scale == null || (v.optimized_auto_scale.maximum_instances >= 0 && v.optimized_auto_scale.maximum_instances <= 1000)
      )
    ])
    error_message = "must be between 0 and 1000"
  }
  validation {
    condition = alltrue([
      for k, v in var.kusto_clusters : (
        v.language_extension == null || alltrue([for item in v.language_extension : (contains(["PYTHON", "R"], item.name))])
      )
    ])
    error_message = "must be one of: \"PYTHON\", \"R\""
  }
  validation {
    condition = alltrue([
      for k, v in var.kusto_clusters : (
        v.language_extension == null || alltrue([for item in v.language_extension : (contains(["PythonCustomImage", "Python3_11_7", "Python3_11_7_DL", "Python3_10_8", "Python3_10_8_DL", "Python3_6_5", "R"], item.image))])
      )
    ])
    error_message = "must be one of: \"PythonCustomImage\", \"Python3_11_7\", \"Python3_11_7_DL\", \"Python3_10_8\", \"Python3_10_8_DL\", \"Python3_6_5\", \"R\""
  }
  validation {
    condition = alltrue([
      for k, v in var.kusto_clusters : (
        v.public_ip_type == null || (contains(["DualStack", "IPv4"], v.public_ip_type))
      )
    ])
    error_message = "must be one of: \"DualStack\", \"IPv4\""
  }
  validation {
    condition = alltrue([
      for k, v in var.kusto_clusters : (
        v.zones == null || (alltrue([for x in v.zones : length(x) > 0]))
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.kusto_clusters : (
        v.tags == null || (length(v.tags) <= 50)
      )
    ])
    error_message = "[from tags.Validate: invalid when len(value) > 50]"
  }
  # Note: 4 additional provider-side validators are enforced at apply time but not mirrored as validation{} blocks here (bespoke or non-mechanically-translatable).
}

