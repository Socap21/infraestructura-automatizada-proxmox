# 🚀 Infraestructura Automatizada con n8n, Packer y Proxmox VE

![n8n](https://img.shields.io/badge/n8n-Workflow%20Automation-orange?logo=n8n)
![Packer](https://img.shields.io/badge/Packer-HashiCorp-blue?logo=hashicorp)
![Proxmox](https://img.shields.io/badge/Proxmox-VE%208.4-E57000?logo=proxmox)
![Debian](https://img.shields.io/badge/Debian-13%20Trixie-A81D33?logo=debian)
![License](https://img.shields.io/badge/License-MIT-green)

> Automatización completa del ciclo de vida de templates de máquinas virtuales en Proxmox, orquestado por n8n y construido con HashiCorp Packer. Incluye instalación desatendida de Debian 13, gestión segura de credenciales y notificaciones automáticas por email.

---

## 📋 Tabla de Contenidos

- [Descripción](#-descripción)
- [Arquitectura](#-arquitectura)
- [Tecnologías](#-tecnologías)
- [Requisitos previos](#-requisitos-previos)
- [Estructura del proyecto](#-estructura-del-proyecto)
- [Configuración del ambiente](#-configuración-del-ambiente)
- [Uso](#-uso)
- [Flujo n8n](#-flujo-n8n)
- [Resultados](#-resultados)
- [Autor](#-autor)

---

## 📖 Descripción

Este proyecto automatiza la creación de templates de máquinas virtuales en **Proxmox VE** usando:

- **n8n** como orquestador del flujo de trabajo
- **HashiCorp Packer** para construir la imagen de la VM
- **Preseed** para la instalación desatendida de Debian 13
- **Gmail SMTP** para notificaciones automáticas de éxito o fallo

El proceso completo corre de forma autónoma en ~50 minutos sin intervención humana, al final del cual Proxmox tiene un template de Debian 13 listo para clonar.

---

## 🏗 Arquitectura

```
┌─────────────────────────────────────────────────────┐
│              VMware Workstation (Host)               │
│                                                     │
│  ┌──────────────────────┐  ┌──────────────────────┐ │
│  │    Proxmox VE 8.4    │  │   Ubuntu Server      │ │
│  │   192.168.100.10     │  │   192.168.100.20     │ │
│  │                      │  │                      │ │
│  │  ┌────────────────┐  │  │  ┌────────────────┐  │ │
│  │  │ VM 9000        │  │  │  │      n8n       │  │ │
│  │  │ debian-build   │  │◄─┼──│   port 5678    │  │ │
│  │  │ 192.168.100.50 │  │  │  └────────────────┘  │ │
│  │  └───────┬────────┘  │  │  ┌────────────────┐  │ │
│  │          │ convierte │  │  │     Packer     │  │ │
│  │  ┌───────▼────────┐  │  │  │  proxmox plugin│  │ │
│  │  │    Template    │  │  │  └────────────────┘  │ │
│  │  │ debian-13-tpl  │  │  └──────────────────────┘ │
│  │  └────────────────┘  │                           │
│  └──────────────────────┘                           │
│                                                     │
│         VMnet3 NAT — 192.168.100.0/24               │
└─────────────────────────────────────────────────────┘
```

---

## 🛠 Tecnologías

| Herramienta | Versión | Función |
|---|---|---|
| n8n | Latest | Orquestación del flujo |
| HashiCorp Packer | Latest | Construcción de imagen |
| Proxmox VE | 8.4 | Hipervisor destino |
| Debian | 13 Trixie | Sistema operativo |
| Ubuntu Server | 22.04 LTS | Host de n8n y Packer |
| VMware Workstation | Pro | Virtualización del lab |

---

## ✅ Requisitos previos

- VMware Workstation con VMnet3 configurado en modo **NAT** (`192.168.100.0/24`)
- Proxmox VE 8.4 instalado en VM VMware (`192.168.100.10`)
- Ubuntu Server instalado en VM VMware (`192.168.100.20`)
- n8n instalado en Ubuntu (`npm install -g n8n`)
- Packer instalado en Ubuntu con plugin de Proxmox
- ISO de Debian 13 descargado en el storage local de Proxmox
- API Token de Proxmox con rol `PVEAdmin`
- Cuenta de Gmail con App Password habilitado

---

## 📁 Estructura del proyecto

```
infraestructura-automatizada-proxmox/
│
├── packer/
│   ├── debian.pkr.hcl          # Configuración principal de Packer
│   ├── secret.pkrvars.hcl.example  # Plantilla de variables secretas
│   └── http/
│       └── preseed.cfg         # Instalación desatendida de Debian
│
├── n8n/
│   └── workflow.json           # Flujo exportado de n8n
│
├── docs/
│   └── informe.pdf             # Informe técnico del proyecto
│
├── scripts/
│   └── setup-proxmox-token.sh  # Script para configurar el API token
│
├── .gitignore
└── README.md
```

---

## ⚙️ Configuración del ambiente

### 1. Configurar API Token en Proxmox

```bash
# Crear token
pveum user token add root@pam packer-token --privsep=0

# Asignar permisos
pveum acl modify / --token 'root@pam!packer-token' --role PVEAdmin

# Verificar
pveum acl list
```

### 2. Configurar variables secretas de Packer

```bash
# Copiar plantilla
cp packer/secret.pkrvars.hcl.example packer/secret.pkrvars.hcl

# Editar con tu token secret
nano packer/secret.pkrvars.hcl

# Proteger el archivo
chmod 600 packer/secret.pkrvars.hcl
```

### 3. Descargar ISO en Proxmox

En la interfaz web de Proxmox:
```
Storage 'local' → ISO Images → Download from URL
URL: https://cdimage.debian.org/debian-cd/current/amd64/iso-cd/debian-13.x.x-amd64-netinst.iso
```

### 4. Importar flujo en n8n

```
n8n → Menú (···) → Import from file → seleccionar n8n/workflow.json
```

Reconectar credenciales:
- **SSH Private Key account** → llave privada del servidor Ubuntu
- **SMTP account** → Gmail con App Password

---

## 🚀 Uso

### Ejecutar el flujo completo

1. Abre n8n en `http://192.168.100.20:5678`
2. Abre el workflow importado
3. Clic en **"Execute workflow"**
4. Espera ~50 minutos
5. Revisa tu email para la notificación de resultado

### Ejecutar Packer directamente (para pruebas)

```bash
cd packer/

# Validar configuración
packer validate \
  -var "iso_url=local:iso/debian-13.3.0-amd64-netinst.iso" \
  debian.pkr.hcl

# Construir template
PACKER_LOG=1 PACKER_LOG_PATH=/tmp/packer-debug.log \
packer build \
  -var "iso_url=local:iso/debian-13.3.0-amd64-netinst.iso" \
  -var-file="secret.pkrvars.hcl" \
  debian.pkr.hcl
```

---

## 🔄 Flujo n8n

El flujo consta de 6 nodos:

```
Manual Trigger
      ↓
HTTP Request ──── GET cdimage.debian.org
      ↓
Code JavaScript ── Referencia ISO local en Proxmox
      ↓
SSH Execute ─────── packer build (via SSH a Ubuntu)
      ↓           ↓
Email Éxito ✅   Email Error ❌
```

### Nodos configurados

| Nodo | Tipo | Función |
|---|---|---|
| Manual Trigger | Trigger | Inicia el flujo manualmente |
| HTTP Request | HTTP | Consulta repositorio oficial de Debian |
| Code JavaScript | Code | Retorna referencia al ISO local de Proxmox |
| Execute a command | SSH | Ejecuta `packer build` en Ubuntu |
| Email Éxito | Send Email | Notifica creación exitosa del template |
| Email Error | Send Email | Notifica fallo con mensaje de error |

---

## 📊 Resultados

| Métrica | Valor |
|---|---|
| Tiempo total del proceso | ~50 minutos |
| VM ID del template | 9000 |
| Nombre del template | `debian-13-template` |
| Sistema operativo | Debian GNU/Linux 13 (Trixie) |
| Kernel | 6.12.63+deb13-amd64 |
| Disco | 20 GB (local-lvm) |
| Memoria | 2 GB |
| Núcleos | 2 vCPU |

---

## ⚠️ Consideraciones de seguridad

- El archivo `secret.pkrvars.hcl` contiene el token secret de Proxmox — **nunca subirlo a GitHub**
- El `.gitignore` ya excluye este archivo automáticamente
- Usar siempre App Passwords de Google en lugar de la contraseña principal
- El token de Proxmox debe tener solo los permisos necesarios

---

## 👨‍💻 Autor

**Oscar Patiño**

[![GitHub](https://img.shields.io/badge/GitHub-Oscar%20Patiño-181717?logo=github)](https://github.com/OscarPatiño)

---

## 📄 Licencia

Este proyecto está bajo la licencia MIT — ver el archivo [LICENSE](LICENSE) para más detalles.
