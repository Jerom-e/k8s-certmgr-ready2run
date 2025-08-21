# 🎓 k8s-certmgr-ready2run

Déploiement automatisé de **Cert-Manager** dans Kubernetes via **Terraform** et **Helm**, incluant une configuration prête à l’emploi pour une **autorité de certification interne (CA)** et des **ClusterIssuers**.  
Ce projet a pour objectif de fournir une base standardisée et reproductible pour la gestion des certificats TLS dans un cluster Kubernetes.

---

## 📂 Structure du projet

```text
├── 01_install-cert-mgr.tf # Module Terraform pour déployer cert-manager
├── sh
│ └── script01-deploy-crt-mgr.sh # Script Bash d’installation et configuration
└── yaml
├── 00-namespace.yaml # Namespace dédié au cert-manager
├── 01-helm-values.yaml # Valeurs personnalisées pour le chart Helm
├── 02-issuers-ca-certificate.yaml # Certificat racine interne (CA)
├── 03-issuers-ca-clusterissuer.yaml # ClusterIssuer basé sur la CA interne
└── 04-issuers-selfsigned.yaml # Issuer autosigné (bootstrap)
```

---

## 🚀 Fonctionnalités

- Déploiement **automatisé** de cert-manager avec Helm.
- Configuration d’une **CA interne** pour générer et signer des certificats TLS.
- Gestion de la sécurité multi-cluster via Terraform.
- Scripts reproductibles et prêts à l’emploi.
- Installation rapide (`terraform apply` ou script Bash).

---

## 🔧 Prérequis

- Un cluster Kubernetes accessible (`kubectl` configuré).
- Terraform ≥ 1.3
- Helm ≥ 3.9
- Accès réseau sortant vers `https://charts.jetstack.io`

---

## 📜 Installation

### Option 1 – Terraform

```bash
terraform init
terraform apply -auto-approve
```

Ce projet illustre :

La capacité à standardiser et automatiser la gestion de certificats dans Kubernetes.

Une démarche d’industrialisation : reproductibilité, auditabilité et sécurité renforcée.

L’utilisation de bonnes pratiques DevOps (IaC avec Terraform, packaging avec Helm, scripts simples).

Une valeur ajoutée claire pour l’entreprise : réduction du risque lié aux certificats expirés, gain de temps pour les équipes et confiance dans les déploiements.


Projet maintenu par Jérôme – IaC & DevOps Engineer.




