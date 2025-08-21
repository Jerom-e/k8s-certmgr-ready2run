#!/bin/bash

set -e
echo -e "${BLUE}"
cat <<'EOF'
 ░▒▓██████▓▒░░▒▓████████▓▒░▒▓███████▓▒░▒▓████████▓▒░      ░▒▓██████████████▓▒░ ░▒▓██████▓▒░░▒▓███████▓▒░  
░▒▓█▓▒░░▒▓█▓▒░▒▓█▓▒░      ░▒▓█▓▒░░▒▓█▓▒░ ░▒▓█▓▒░          ░▒▓█▓▒░░▒▓█▓▒░░▒▓█▓▒░▒▓█▓▒░░▒▓█▓▒░▒▓█▓▒░░▒▓█▓▒░ 
░▒▓█▓▒░      ░▒▓█▓▒░      ░▒▓█▓▒░░▒▓█▓▒░ ░▒▓█▓▒░          ░▒▓█▓▒░░▒▓█▓▒░░▒▓█▓▒░▒▓█▓▒░      ░▒▓█▓▒░░▒▓█▓▒░ 
░▒▓█▓▒░      ░▒▓██████▓▒░ ░▒▓███████▓▒░  ░▒▓█▓▒░          ░▒▓█▓▒░░▒▓█▓▒░░▒▓█▓▒░▒▓█▓▒▒▓███▓▒░▒▓███████▓▒░  
░▒▓█▓▒░      ░▒▓█▓▒░      ░▒▓█▓▒░░▒▓█▓▒░ ░▒▓█▓▒░          ░▒▓█▓▒░░▒▓█▓▒░░▒▓█▓▒░▒▓█▓▒░░▒▓█▓▒░▒▓█▓▒░░▒▓█▓▒░ 
░▒▓█▓▒░░▒▓█▓▒░▒▓█▓▒░      ░▒▓█▓▒░░▒▓█▓▒░ ░▒▓█▓▒░          ░▒▓█▓▒░░▒▓█▓▒░░▒▓█▓▒░▒▓█▓▒░░▒▓█▓▒░▒▓█▓▒░░▒▓█▓▒░ 
 ░▒▓██████▓▒░░▒▓████████▓▒░▒▓█▓▒░░▒▓█▓▒░ ░▒▓█▓▒░          ░▒▓█▓▒░░▒▓█▓▒░░▒▓█▓▒░░▒▓██████▓▒░░▒▓█▓▒░░▒▓█▓▒░  
       🎓 Automated Cert Manager Installer 🛡️
EOF
echo -e "${NC}"

# 🎨 Couleurs
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[1;34m'
NC='\033[0m' # No Color

# 📁 Chemins
BASE_DIR="yaml"
NAMESPACE="kubernetes-crt-mgr"
KUBECONFIG_FILE="$HOME/.kube/config_int"
export KUBECONFIG="$KUBECONFIG_FILE"


echo -e "${BLUE}🔧 Déploiement de Cert Manager avec Helm et configuration d'une CA interne${NC}"

# Étape 1 : Création du namespace
echo -e "${YELLOW}🚀 Création du namespace '${NAMESPACE}'...${NC}"
kubectl apply -f "${BASE_DIR}/00-namespace.yaml"

# Étape 2 : Ajout du repo Helm et installation
echo -e "${YELLOW}📦 Installation de cert-manager via Helm...${NC}"
helm repo add jetstack https://charts.jetstack.io
helm repo update

helm upgrade --install cert-manager jetstack/cert-manager \
  --namespace "${NAMESPACE}" \
  --create-namespace \
  --wait \
  --values "${BASE_DIR}/01-helm-values.yaml"

# 3. Attente des CRDs
echo -e "${YELLOW}⏳ Vérification des CRDs...${NC}"
for i in {1..20}; do
  if kubectl get crd clusterissuers.cert-manager.io &>/dev/null; then
    echo -e "${GREEN}✅ CRDs cert-manager disponibles${NC}"
    break
  fi
  echo -n "."
  sleep 2
done

if ! kubectl get crd clusterissuers.cert-manager.io &>/dev/null; then
  echo -e "${RED}❌ Les CRDs cert-manager ne sont pas disponibles après 40s. Abandon.${NC}"
  exit 1
fi

# Étape 4 : Déploiement des issuers
echo -e "${YELLOW}🔑 Déploiement des ClusterIssuers et certificat CA...${NC}"
kubectl apply -f "${BASE_DIR}/02-issuers-ca-certificate.yaml"
kubectl apply -f "${BASE_DIR}/02-issuers-ca-clusterissuer.yaml"
kubectl apply -f "${BASE_DIR}/02-issuers-selfsigned.yaml"


# Attente de la création du secret CA
echo -e "${YELLOW}⏳ Attente de la création du certificat CA (internal-ca)...${NC}"
kubectl wait --for=condition=Ready certificate/internal-ca -n "${NAMESPACE}" --timeout=60s

