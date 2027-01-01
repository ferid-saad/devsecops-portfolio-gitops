#!/usr/bin/env bash
# Déploie une version existante dans un environnement : bash promouvoir.sh <env> <tag>
set -euo pipefail
cd "$(dirname "$0")"

ENV="${1:?environnement manquant : dev, staging ou production}"
TAG="${2:?tag manquant}"
FICHIER="environments/$ENV/kustomization.yaml"

[[ -f "$FICHIER" ]] || { echo "Environnement inconnu : $ENV"; exit 1; }

# On refuse un tag qui n'existe pas dans le registre
for image in devsecops-portfolio devsecops-api devsecops-api-migrate; do
  docker manifest inspect "ghcr.io/ferid-saad/$image:$TAG" > /dev/null ||
    { echo "Image introuvable : $image:$TAG"; exit 1; }
done

sed -i "s/newTag: \".*\"/newTag: \"$TAG\"/" "$FICHIER"
git add "$FICHIER"
if git diff --cached --quiet; then
  echo "$ENV utilise déjà $TAG"
  exit 0
fi
git commit -m "deploy($ENV): version $TAG"
git push

# Évite d'attendre la prochaine lecture périodique du dépôt par Argo CD
kubectl annotate application "portfolio-$ENV" -n argocd argocd.argoproj.io/refresh=normal --overwrite
