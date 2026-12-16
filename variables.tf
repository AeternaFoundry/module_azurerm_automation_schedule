variable "automation_schedules" {
  description = <<EOT
Map of automation_schedules, attributes below
Required:
    - automation_account_name
    - frequency
    - name
    - resource_group_name
Optional:
    - description
    - expiry_time
    - interval
    - month_days
    - start_time
    - timezone
    - week_days
    - monthly_occurrence (block):
        - day (required)
        - occurrence (required)
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
        - update (optional)
EOT

  type = map(object({
    automation_account_name = string
    frequency               = string
    name                    = string
    resource_group_name     = string
    description             = optional(string)
    expiry_time             = optional(string)
    interval                = optional(number)
    month_days              = optional(set(number))
    start_time              = optional(string)
    timezone                = optional(string)
    week_days               = optional(set(string))
    monthly_occurrence = optional(object({
      day        = string
      occurrence = number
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
      for k, v in var.automation_schedules : (
        can(regex("^[^<>*%&:\\\\?.+/]{0,127}[^<>*%&:\\\\?.+/\\s]$", v.name))
      )
    ])
    error_message = "The name length must be from 1 to 128 characters. The name cannot contain special characters < > * % & : \\ ? . + / and cannot end with a whitespace character."
  }
  validation {
    condition = alltrue([
      for k, v in var.automation_schedules : (
        length(v.resource_group_name) <= 90
      )
    ])
    error_message = "[from resourcegroups.ValidateName: invalid when len(value) > 90]"
  }
  validation {
    condition = alltrue([
      for k, v in var.automation_schedules : (
        !endswith(v.resource_group_name, ".")
      )
    ])
    error_message = "[from resourcegroups.ValidateName: must not end with \".\"]"
  }
  validation {
    condition = alltrue([
      for k, v in var.automation_schedules : (
        length(v.resource_group_name) != 0
      )
    ])
    error_message = "[from resourcegroups.ValidateName: invalid when len(value) == 0]"
  }
  validation {
    condition = alltrue([
      for k, v in var.automation_schedules : (
        can(regex("^[-\\w._()]+$", v.resource_group_name))
      )
    ])
    error_message = "[from resourcegroups.ValidateName: must match ^[-\\w._()]+$]"
  }
  validation {
    condition = alltrue([
      for k, v in var.automation_schedules : (
        can(regex("^[0-9a-zA-Z][-0-9a-zA-Z]{4,48}[0-9a-zA-Z]$", v.automation_account_name))
      )
    ])
    error_message = "The account name must start with a letter or number.  The account name can contain letters, numbers, and dashes. The final character must be a letter or a number. The account name length must be from 6 to 50 characters."
  }
  validation {
    condition = alltrue([
      for k, v in var.automation_schedules : (
        contains(["Day", "Hour", "Month", "OneTime", "Week"], v.frequency)
      )
    ])
    error_message = "must be one of: \"Day\", \"Hour\", \"Month\", \"OneTime\", \"Week\""
  }
  validation {
    condition = alltrue([
      for k, v in var.automation_schedules : (
        v.interval == null || (v.interval >= 1 && v.interval <= 100)
      )
    ])
    error_message = "must be between 1 and 100"
  }
  validation {
    condition = alltrue([
      for k, v in var.automation_schedules : (
        v.week_days == null || (alltrue([for x in v.week_days : contains(["Friday", "Monday", "Saturday", "Sunday", "Thursday", "Tuesday", "Wednesday"], x)]))
      )
    ])
    error_message = "must be one of: \"Friday\", \"Monday\", \"Saturday\", \"Sunday\", \"Thursday\", \"Tuesday\", \"Wednesday\""
  }
  validation {
    condition = alltrue([
      for k, v in var.automation_schedules : (
        v.month_days == null || (alltrue([for x in v.month_days : (x >= -1 && x <= 31)]))
      )
    ])
    error_message = "all of: must be between -1 and 31 (1 further check(s) enforced by the provider, not mirrored here)"
  }
  validation {
    condition = alltrue([
      for k, v in var.automation_schedules : (
        v.monthly_occurrence == null || (contains(["Friday", "Monday", "Saturday", "Sunday", "Thursday", "Tuesday", "Wednesday"], v.monthly_occurrence.day))
      )
    ])
    error_message = "must be one of: \"Friday\", \"Monday\", \"Saturday\", \"Sunday\", \"Thursday\", \"Tuesday\", \"Wednesday\""
  }
  validation {
    condition = alltrue([
      for k, v in var.automation_schedules : (
        v.monthly_occurrence == null || ((v.monthly_occurrence.occurrence >= -1 && v.monthly_occurrence.occurrence <= 5))
      )
    ])
    error_message = "all of: must be between -1 and 5 (1 further check(s) enforced by the provider, not mirrored here)"
  }
  # Note: 3 additional provider-side validators are enforced at apply time but not mirrored as validation{} blocks here (bespoke or non-mechanically-translatable).
}

