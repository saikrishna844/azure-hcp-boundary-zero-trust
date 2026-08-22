# 🔐 Azure Zero-Trust Private VM Access with HCP Boundary, Microsoft Entra ID & Terraform

A hands-on Zero Trust project demonstrating secure SSH access to a **private Azure Linux VM** through **HCP HashiCorp Boundary**, using **Microsoft Entra ID (OIDC)** for authentication, **Boundary RBAC** for authorization, **self-managed ingress and egress workers**, and **SSH credential injection**.

The target VM is reached through its **private IP only**, and the end user does not need to manually provide the target VM's SSH private key during the final Boundary connection.

---

## 🚀 Project Objective

Traditional infrastructure access often depends on public IP addresses, bastion hosts, VPNs, and long-lived credentials distributed to administrators.

This project demonstrates a different model:

> **Authenticate the user, authorize the exact resource, broker the connection, and expose only what is required.**

The goal was to allow a Microsoft Entra ID-authenticated user to securely reach a private Azure VM through HCP Boundary while keeping the target VM off the public internet.

---

## 🏗️ Architecture

![Zero Trust Azure architecture using Microsoft Entra ID, HCP Boundary, ingress and egress workers, and a private Azure VM](docs/screenshots/01-architecture.png)

### Network layout

| Component | Network / Address | Purpose |
|---|---|---|
| Access VNet | `10.10.0.0/16` | Hosts the ingress worker |
| Ingress subnet | `10.10.1.0/24` | Client-facing Boundary worker |
| Private VNet | `10.20.0.0/16` | Hosts private infrastructure |
| Egress subnet | `10.20.1.0/24` | Boundary egress worker |
| Target subnet | `10.20.2.0/24` | Private Linux target |
| Ingress worker | `10.10.1.10` | Receives Boundary client traffic |
| Egress worker | `10.20.1.10` | Reaches private target |
| Private Linux VM | `10.20.2.10` | Final SSH destination |

---

## 🧰 Technologies Used

- Microsoft Azure
- Terraform
- HCP HashiCorp Boundary
- Microsoft Entra ID
- OpenID Connect (OIDC)
- Azure Virtual Networks and Network Security Groups
- Ubuntu Linux
- SSH
- Boundary RBAC
- Boundary Host Catalogs and Host Sets
- Boundary Credential Stores
- Boundary Injected Application Credentials
- PowerShell
- Azure CLI

---

## 🔐 Security Model

This project deliberately separates **authentication** from **authorization**.

### 1. Authentication — Microsoft Entra ID

Microsoft Entra ID answers:

> **Who is the user?**

The user authenticates to HCP Boundary using OIDC.

```text
User
  ↓
Microsoft Entra ID
  ↓
OIDC
  ↓
HCP Boundary
```

### Authentication proof

![Successful HCP Boundary authentication through Microsoft Entra ID OIDC](docs/screenshots/03-entra-oidc-success.png)

A successful OIDC login creates/maps the corresponding Boundary user.

### 2. Authorization — Boundary RBAC

Boundary answers:

> **What infrastructure is this user allowed to access?**

The project uses the `Private-VM-Users` role with least-privilege target and session permissions.

```text
ids=*;type=target;actions=authorize-session,list,read
ids=*;type=session;actions=cancel:self,list,read:self
```

### RBAC proof

![Boundary RBAC role showing Entra-authenticated principal, authorize-session grant and project grant scope](docs/screenshots/04-boundary-rbac-role.png)

Authentication alone is not enough. The authenticated identity must also receive explicit Boundary authorization.

---

## 👷 Boundary Worker Design

The project uses HCP-managed workers plus self-managed Azure workers.

### Worker registration proof

![HCP Boundary worker inventory showing managed and self-managed worker registrations](docs/screenshots/02-boundary-workers.png)

The self-managed workers are tagged so that the target can select the correct route.

### Ingress worker

```text
cloud = azure
type  = ingress
```

### Egress worker

```text
cloud = azure
type  = egress
```

The target uses worker filters:

```text
Ingress:
"ingress" in "/tags/type"

Egress:
"egress" in "/tags/type"
```

### Worker-routing proof

![Boundary target worker filters routing the client through ingress and egress workers](docs/screenshots/05-worker-routing.png)

The resulting data path is:

```text
Boundary Client
      ↓
Ingress Worker
      ↓
Egress Worker
      ↓
Private Linux VM
```

---

## 🧭 Boundary Resource Model

```text
Azure-Zero-Trust
│
└── Private-VM-Access
    │
    ├── Target
    │   └── private-linux-ssh
    │
    ├── Host Catalog
    │   └── azure-private-hosts
    │       ├── Host
    │       │   └── private-linux-01
    │       │       └── 10.20.2.10
    │       │
    │       └── Host Set
    │           └── linux-production-hosts
    │
    ├── Credential Store
    │   └── azure-linux-credentials
    │
    └── Role
        └── Private-VM-Users
```

---

## 🖥️ Host Catalog and Host Set

The private target was registered in a static host catalog.

### Host

```text
Name:    private-linux-01
Address: 10.20.2.10
```

### Host Set

```text
linux-production-hosts
```

The host was added to the host set, and the host set was attached to the SSH target.

### Host-set proof

![Boundary host set containing the private Linux host](docs/screenshots/07-host-set.png)

This relationship is important because Boundary must be able to resolve the target to an actual private host.

```text
private-linux-ssh
      ↓
linux-production-hosts
      ↓
private-linux-01
      ↓
10.20.2.10
```

---

## 🔑 SSH Credential Injection

A Boundary credential store holds the SSH username and key pair used for the private VM.

The credential is attached to the SSH target as an:

```text
Injected Application Credential
```

### Credential-injection proof

![Boundary target injected application credential using a username and SSH key pair](docs/screenshots/06-credential-injection.png)

During the final connection, the end user runs:

```powershell
boundary connect ssh -target-id "<TARGET_ID>"
```

The user does **not** manually provide:

```text
-i private-key
password
target SSH private key
```

Boundary handles the target credential during the session flow.

---

## 🛡️ Least-Privilege Network Access

The lab restricts network access at multiple layers:

- SSH access to the ingress VM is limited to the administrator public IP.
- Boundary proxy traffic uses port `9202` and is limited to required sources.
- The egress worker can reach the private target on SSH port `22`.
- The target is reached through private address `10.20.2.10`.
- The private target does not require direct internet exposure for user SSH access.

This combines identity controls with network segmentation rather than relying on either one alone.

---

## ✅ End-to-End Validation

The final command was:

```powershell
boundary connect ssh -target-id "<SSH_TARGET_ID>"
```

The session successfully reached the private VM.

### Final proof — successful private SSH session

![Successful HCP Boundary SSH session to the private Azure Linux VM at 10.20.2.10](docs/screenshots/08-final-ssh-success.png)

The successful terminal showed:

```text
Welcome to Ubuntu 22.04.5 LTS

IPv4 address for eth0: 10.20.2.10

azureadmin@vm-private-target:~$
```

### Validated end-to-end path

```text
Microsoft Entra ID Authentication      ✅
HCP Boundary OIDC                      ✅
Boundary RBAC Authorization            ✅
Ingress Worker                         ✅
Egress Worker                          ✅
Host Catalog                           ✅
Host Set                               ✅
Private Host Resolution                ✅
SSH Credential Injection               ✅
Private VM Connectivity                ✅
End-to-End SSH Session                 ✅
```

---

## 🔍 Real Troubleshooting Lessons

This project also produced several practical troubleshooting lessons.

### 1. Boundary client could not reach ingress worker

The client initially failed to reach the self-managed ingress worker on `9202`.

**Cause:** the NSG did not allow the administrator workstation to reach the Boundary proxy listener.

**Validation:**

```powershell
Test-NetConnection <INGRESS_PUBLIC_IP> -Port 9202
```

After correcting the NSG:

```text
TcpTestSucceeded : True
```

### 2. Target returned `No host sources or address found`

The target referenced a host set, but the host set initially contained no actual host.

**Fix:**

```text
private-linux-ssh
      ↓
linux-production-hosts
      ↓
private-linux-01
      ↓
10.20.2.10
```

### 3. SSH session closed after the Boundary tunnel was created

Network connectivity to the target was working, but SSH authentication still failed.

**Cause:** the public key trusted by the target VM did not match the private key configured for Boundary credential injection.

**Fix:** validated SSH key fingerprints, installed the matching public key, and retried the Boundary session successfully.

These are useful examples of troubleshooting identity, networking, resource relationships, and credential layers separately.

---

## 📁 Suggested Repository Structure

```text
azure-hcp-boundary-zero-trust/
│
├── terraform/
│   ├── main.tf
│   ├── variables.tf
│   ├── outputs.tf
│   ├── providers.tf
│   └── terraform.tfvars.example
│
├── docs/
│   └── screenshots/
│       ├── 01-architecture.png
│       ├── 02-boundary-workers.png
│       ├── 03-entra-oidc-success.png
│       ├── 04-boundary-rbac-role.png
│       ├── 05-worker-routing.png
│       ├── 06-credential-injection.png
│       ├── 07-host-set.png
│       └── 08-final-ssh-success.png
│
├── .gitignore
└── README.md
```

---

## 🔒 Repository Security

Never commit:

```text
*.tfstate
*.tfstate.*
*.pem
*.key
terraform.tfvars
.env
client secrets
SSH private keys
Boundary tokens
```

Recommended `.gitignore`:

```gitignore
.terraform/
*.tfstate
*.tfstate.*
*.tfvars
*.pem
*.key
.env
crash.log
override.tf
override.tf.json
*_override.tf
*_override.tf.json
```

Before publishing screenshots, verify that no secret, private key, access token, client secret, or other credential is visible.

---

## 💡 What This Project Demonstrates

Zero Trust infrastructure access is not simply about removing public IP addresses.

A stronger design combines:

```text
Identity
   +
Authentication
   +
Authorization
   +
Network segmentation
   +
Session brokering
   +
Credential protection
   +
Auditability
```

Microsoft Entra ID establishes identity.

Boundary determines whether that identity can access the target.

Ingress and egress workers provide the controlled connectivity path.

Credential injection enables the target session without requiring the end user to manually supply the target credential.

---

## 🔮 Future Enhancements

The current Boundary implementation is fully functional. Possible future enhancements include:

- HashiCorp Vault integration
- Short-lived SSH certificates
- Dynamic Azure host catalogs
- More Boundary configuration managed through Terraform
- HCP audit/session monitoring
- Session recording
- Entra groups mapped to Boundary roles
- Multiple Azure VNets or subscriptions
- Azure Firewall integration
- Private DNS
- Microsoft Entra Conditional Access and MFA policies

> Vault is intentionally listed as a future enhancement and is **not** claimed as part of the completed implementation.

---

## 🎯 Final Result

> **Secure identity-based access to a private Azure Linux VM through HCP Boundary, authenticated with Microsoft Entra ID, authorized with Boundary RBAC, routed through ingress and egress workers, and completed using SSH credential injection.**

```text
User
 ↓
Microsoft Entra ID
 ↓
HCP Boundary
 ↓
RBAC
 ↓
Ingress Worker
 ↓
Egress Worker
 ↓
Private Azure VM
 ↓
SSH Access Successful ✅
```

---

## 🏷️ Topics

`azure` `terraform` `hashicorp-boundary` `microsoft-entra-id` `zero-trust` `devops` `cloud-security` `oidc` `ssh` `infrastructure-as-code` `identity-access-management` `pam`
