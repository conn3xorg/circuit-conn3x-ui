variable "hosts" {
  type        = any
  description = "Hosts to configure: a map of names to addresses, or to host objects with an address and optional host_key, user, port, private_key_file or jump_hosts."
}

variable "ssh_user" {
  type        = string
  default     = "root"
  description = "User to log in as."
}

variable "ssh_port" {
  type        = number
  default     = 22
  description = "SSH port."
}

variable "ssh_private_key_file" {
  type        = string
  default     = null
  description = "Path to a private key. When null, Conn3x uses the SSH agent."
}

variable "ssh_known_hosts_file" {
  type        = string
  default     = null
  description = "known_hosts file to check host keys against. When null, ~/.ssh/known_hosts."
}

variable "ssh_become" {
  type        = bool
  default     = false
  description = "Run commands as root through sudo."
}



variable "conn3x_ui_version" {
  type        = string
  default     = "0.8.2"
  nullable    = false
  description = "conn3x-ui release to install, without the leading v. Null means the default."

  validation {
    condition     = can(regex("^[0-9]+\\.[0-9]+\\.[0-9]+(-[0-9A-Za-z.]+)?$", var.conn3x_ui_version))
    error_message = "conn3x_ui_version is a release number without the leading v, such as \"0.5.0\"."
  }
}

variable "conn3x_ui_checksums" {
  type        = map(string)
  nullable    = false
  description = "SHA-256 of the conn3x-ui release archive for each architecture, from the release's checksums.txt. Change these with conn3x_ui_version. Null means the default."
  default = {
    amd64 = "3789c6e344d63f95f5f54db86254700678165d735e50bbdc50e3c4170c761d81"
    arm64 = "947c2badf7337549bd1ee76c56c22682b0d1d388040b37c5e31c911bed2a2458"
  }
}

variable "conn3x_version" {
  type        = string
  default     = "0.55.0"
  nullable    = false
  description = "Conn3x release the UI runs plans and applies with, without the leading v. A project can name another binary. Null means the default."

  validation {
    condition     = can(regex("^[0-9]+\\.[0-9]+\\.[0-9]+(-[0-9A-Za-z.]+)?$", var.conn3x_version))
    error_message = "conn3x_version is a release number without the leading v, such as \"0.55.0\"."
  }
}

variable "conn3x_checksums" {
  type        = map(string)
  nullable    = false
  description = "SHA-256 of the conn3x release archive for each architecture, from the release's checksums.txt. Change these with conn3x_version. Null means the default."
  default = {
    amd64 = "3c9ab7e231b49af42e86a54bce0f925d098bdc3db44bcfb69f426dee58b897ac"
    arm64 = "27e75bf2309f639953ad758f07e7557f9b1b88bf12804ce6497a7a900e7819ab"
  }
}

variable "listen" {
  type        = string
  default     = "127.0.0.1:8080"
  description = "Address the UI listens on. Keep it on loopback and put a TLS proxy in front to reach it from elsewhere: off localhost, the session cookie needs https."

  validation {
    condition     = can(regex("^[0-9A-Za-z.:\\[\\]-]*:[0-9]+$", var.listen))
    error_message = "listen is host:port, such as \"127.0.0.1:8080\"."
  }
}

variable "extra_args" {
  type        = list(string)
  default     = []
  description = "More flags for conn3x-ui serve, such as the -oidc-* ones for single sign-on. Each one is passed as a single argument, as written. Keep secrets out: use -oidc-client-secret-file."

  # Each flag is quoted into the unit's ExecStart, which quoting can't make
  # safe for a newline: that would start a new line of the unit.
  validation {
    condition     = alltrue([for a in var.extra_args : !can(regex("[\\x00-\\x1f\\x7f]", a))])
    error_message = "extra_args can't contain newlines or other control characters."
  }
}
