variable "vpn_gateway_connections" {
  description = <<EOT
Map of vpn_gateway_connections, attributes below
Required:
    - name
    - remote_vpn_site_id
    - vpn_gateway_id
    - vpn_link (block):
        - bandwidth_mbps (optional)
        - bgp_enabled (optional)
        - connection_mode (optional)
        - custom_bgp_address (optional, block):
            - ip_address (required)
            - ip_configuration_id (required)
        - dpd_timeout_seconds (optional)
        - egress_nat_rule_ids (optional)
        - ingress_nat_rule_ids (optional)
        - ipsec_policy (optional, block):
            - dh_group (required)
            - encryption_algorithm (required)
            - ike_encryption_algorithm (required)
            - ike_integrity_algorithm (required)
            - integrity_algorithm (required)
            - pfs_group (required)
            - sa_data_size_kb (required)
            - sa_lifetime_sec (required)
        - local_azure_ip_address_enabled (optional)
        - name (required)
        - policy_based_traffic_selector_enabled (optional)
        - protocol (optional)
        - ratelimit_enabled (optional)
        - route_weight (optional)
        - shared_key (optional)
        - vpn_site_link_id (required)
Optional:
    - internet_security_enabled
    - routing (block):
        - associated_route_table (required)
        - inbound_route_map_id (optional)
        - outbound_route_map_id (optional)
        - propagated_route_table (optional, block):
            - labels (optional)
            - route_table_ids (required)
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
        - update (optional)
    - traffic_selector_policy (block):
        - local_address_ranges (required)
        - remote_address_ranges (required)
EOT

  type = map(object({
    name                      = string
    remote_vpn_site_id        = string
    vpn_gateway_id            = string
    internet_security_enabled = optional(bool)
    vpn_link = list(object({
      bandwidth_mbps  = optional(number)
      bgp_enabled     = optional(bool)
      connection_mode = optional(string)
      custom_bgp_address = optional(list(object({
        ip_address          = string
        ip_configuration_id = string
      })))
      dpd_timeout_seconds  = optional(number)
      egress_nat_rule_ids  = optional(set(string))
      ingress_nat_rule_ids = optional(set(string))
      ipsec_policy = optional(list(object({
        dh_group                 = string
        encryption_algorithm     = string
        ike_encryption_algorithm = string
        ike_integrity_algorithm  = string
        integrity_algorithm      = string
        pfs_group                = string
        sa_data_size_kb          = number
        sa_lifetime_sec          = number
      })))
      local_azure_ip_address_enabled        = optional(bool)
      name                                  = string
      policy_based_traffic_selector_enabled = optional(bool)
      protocol                              = optional(string)
      ratelimit_enabled                     = optional(bool)
      route_weight                          = optional(number)
      shared_key                            = optional(string)
      vpn_site_link_id                      = string
    }))
    routing = optional(object({
      associated_route_table = string
      inbound_route_map_id   = optional(string)
      outbound_route_map_id  = optional(string)
      propagated_route_table = optional(object({
        labels          = optional(set(string))
        route_table_ids = list(string)
      }))
    }))
    timeouts = optional(object({
      create = optional(string)
      delete = optional(string)
      read   = optional(string)
      update = optional(string)
    }))
    traffic_selector_policy = optional(list(object({
      local_address_ranges  = set(string)
      remote_address_ranges = set(string)
    })))
  }))
  validation {
    condition = alltrue([
      for k, v in var.vpn_gateway_connections : (
        length(v.vpn_link) >= 1
      )
    ])
    error_message = "Each vpn_link list must contain at least 1 items"
  }
  validation {
    condition = alltrue([
      for k, v in var.vpn_gateway_connections : (
        length(v.name) > 0
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.vpn_gateway_connections : (
        can(regex("^(/[^/]+/[^/]+)+$", v.vpn_gateway_id))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.vpn_gateway_connections : (
        can(regex("^(/[^/]+/[^/]+)+$", v.remote_vpn_site_id))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.vpn_gateway_connections : (
        v.routing == null || (can(regex("^(/[^/]+/[^/]+)+$", v.routing.associated_route_table)))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.vpn_gateway_connections : (
        v.routing == null || (v.routing.inbound_route_map_id == null || (can(regex("^(/[^/]+/[^/]+)+$", v.routing.inbound_route_map_id))))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.vpn_gateway_connections : (
        v.routing == null || (v.routing.outbound_route_map_id == null || (can(regex("^(/[^/]+/[^/]+)+$", v.routing.outbound_route_map_id))))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.vpn_gateway_connections : (
        v.routing == null || (v.routing.propagated_route_table == null || (alltrue([for x in v.routing.propagated_route_table.route_table_ids : can(regex("^(/[^/]+/[^/]+)+$", x))])))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.vpn_gateway_connections : (
        v.routing == null || (v.routing.propagated_route_table == null || (v.routing.propagated_route_table.labels == null || (alltrue([for x in v.routing.propagated_route_table.labels : length(x) > 0]))))
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.vpn_gateway_connections : (
        alltrue([for item in v.vpn_link : (length(item.name) > 0)])
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.vpn_gateway_connections : (
        alltrue([for item in v.vpn_link : (can(regex("^(/[^/]+/[^/]+)+$", item.vpn_site_link_id)))])
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.vpn_gateway_connections : (
        alltrue([for item in v.vpn_link : (item.dpd_timeout_seconds == null || (item.dpd_timeout_seconds >= 9 && item.dpd_timeout_seconds <= 3600))])
      )
    ])
    error_message = "must be between 9 and 3600"
  }
  validation {
    condition = alltrue([
      for k, v in var.vpn_gateway_connections : (
        alltrue([for item in v.vpn_link : (item.egress_nat_rule_ids == null || (alltrue([for x in item.egress_nat_rule_ids : can(regex("^(/[^/]+/[^/]+)+$", x))])))])
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.vpn_gateway_connections : (
        alltrue([for item in v.vpn_link : (item.ingress_nat_rule_ids == null || (alltrue([for x in item.ingress_nat_rule_ids : can(regex("^(/[^/]+/[^/]+)+$", x))])))])
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.vpn_gateway_connections : (
        alltrue([for item in v.vpn_link : (item.connection_mode == null || (contains(["Default", "InitiatorOnly", "ResponderOnly"], item.connection_mode)))])
      )
    ])
    error_message = "must be one of: \"Default\", \"InitiatorOnly\", \"ResponderOnly\""
  }
  validation {
    condition = alltrue([
      for k, v in var.vpn_gateway_connections : (
        alltrue([for item in v.vpn_link : (item.route_weight == null || (item.route_weight >= 0))])
      )
    ])
    error_message = "must be at least 0"
  }
  validation {
    condition = alltrue([
      for k, v in var.vpn_gateway_connections : (
        alltrue([for item in v.vpn_link : (item.protocol == null || (contains(["IKEv1", "IKEv2"], item.protocol)))])
      )
    ])
    error_message = "must be one of: \"IKEv1\", \"IKEv2\""
  }
  validation {
    condition = alltrue([
      for k, v in var.vpn_gateway_connections : (
        alltrue([for item in v.vpn_link : (item.bandwidth_mbps == null || (item.bandwidth_mbps >= 1))])
      )
    ])
    error_message = "must be at least 1"
  }
  validation {
    condition = alltrue([
      for k, v in var.vpn_gateway_connections : (
        alltrue([for item in v.vpn_link : (item.shared_key == null || (length(item.shared_key) > 0))])
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.vpn_gateway_connections : (
        alltrue([for item in v.vpn_link : (item.ipsec_policy == null || alltrue([for item in item.ipsec_policy : (item.sa_lifetime_sec >= 300 && item.sa_lifetime_sec <= 172799)]))])
      )
    ])
    error_message = "must be between 300 and 172799"
  }
  validation {
    condition = alltrue([
      for k, v in var.vpn_gateway_connections : (
        alltrue([for item in v.vpn_link : (item.ipsec_policy == null || alltrue([for item in item.ipsec_policy : (item.sa_data_size_kb >= 0 && item.sa_data_size_kb <= 2147483647)]))])
      )
    ])
    error_message = "must be between 0 and 2147483647"
  }
  validation {
    condition = alltrue([
      for k, v in var.vpn_gateway_connections : (
        alltrue([for item in v.vpn_link : (item.ipsec_policy == null || alltrue([for item in item.ipsec_policy : (contains(["AES192", "AES128", "AES256", "DES", "DES3", "GCMAES192", "GCMAES128", "GCMAES256", "None"], item.encryption_algorithm))]))])
      )
    ])
    error_message = "must be one of: \"AES192\", \"AES128\", \"AES256\", \"DES\", \"DES3\", \"GCMAES192\", \"GCMAES128\", \"GCMAES256\", \"None\""
  }
  validation {
    condition = alltrue([
      for k, v in var.vpn_gateway_connections : (
        alltrue([for item in v.vpn_link : (item.ipsec_policy == null || alltrue([for item in item.ipsec_policy : (contains(["GCMAES192", "GCMAES128", "GCMAES256", "MD5", "SHA1", "SHA256"], item.integrity_algorithm))]))])
      )
    ])
    error_message = "must be one of: \"GCMAES192\", \"GCMAES128\", \"GCMAES256\", \"MD5\", \"SHA1\", \"SHA256\""
  }
  validation {
    condition = alltrue([
      for k, v in var.vpn_gateway_connections : (
        alltrue([for item in v.vpn_link : (item.ipsec_policy == null || alltrue([for item in item.ipsec_policy : (contains(["AES192", "AES128", "AES256", "DES", "DES3", "GCMAES128", "GCMAES256"], item.ike_encryption_algorithm))]))])
      )
    ])
    error_message = "must be one of: \"AES192\", \"AES128\", \"AES256\", \"DES\", \"DES3\", \"GCMAES128\", \"GCMAES256\""
  }
  validation {
    condition = alltrue([
      for k, v in var.vpn_gateway_connections : (
        alltrue([for item in v.vpn_link : (item.ipsec_policy == null || alltrue([for item in item.ipsec_policy : (contains(["GCMAES128", "GCMAES256", "MD5", "SHA1", "SHA384", "SHA256"], item.ike_integrity_algorithm))]))])
      )
    ])
    error_message = "must be one of: \"GCMAES128\", \"GCMAES256\", \"MD5\", \"SHA1\", \"SHA384\", \"SHA256\""
  }
  validation {
    condition = alltrue([
      for k, v in var.vpn_gateway_connections : (
        alltrue([for item in v.vpn_link : (item.ipsec_policy == null || alltrue([for item in item.ipsec_policy : (contains(["DHGroup1", "DHGroup14", "DHGroup2", "DHGroup24", "DHGroup2048", "ECP384", "ECP256", "None"], item.dh_group))]))])
      )
    ])
    error_message = "must be one of: \"DHGroup1\", \"DHGroup14\", \"DHGroup2\", \"DHGroup24\", \"DHGroup2048\", \"ECP384\", \"ECP256\", \"None\""
  }
  validation {
    condition = alltrue([
      for k, v in var.vpn_gateway_connections : (
        alltrue([for item in v.vpn_link : (item.ipsec_policy == null || alltrue([for item in item.ipsec_policy : (contains(["ECP384", "ECP256", "None", "PFSMM", "PFS1", "PFS14", "PFS2", "PFS24", "PFS2048"], item.pfs_group))]))])
      )
    ])
    error_message = "must be one of: \"ECP384\", \"ECP256\", \"None\", \"PFSMM\", \"PFS1\", \"PFS14\", \"PFS2\", \"PFS24\", \"PFS2048\""
  }
  validation {
    condition = alltrue([
      for k, v in var.vpn_gateway_connections : (
        alltrue([for item in v.vpn_link : (item.custom_bgp_address == null || alltrue([for item in item.custom_bgp_address : (length(item.ip_configuration_id) > 0)]))])
      )
    ])
    error_message = "must not be empty"
  }
  # Note: 3 additional provider-side validators are enforced at apply time but not mirrored as validation{} blocks here (bespoke or non-mechanically-translatable).
}

