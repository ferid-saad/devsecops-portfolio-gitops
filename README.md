# devsecops-portfolio-gitops

État souhaité du [DevSecOps Portfolio](https://github.com/ferid-saad/devsecops-portfolio) dans Kubernetes.
Argo CD lit ce dépôt et applique automatiquement chaque changement au cluster.

| Dossier | Contenu |
|---|---|
| `base/` | Ressources communes (frontend, API, PostgreSQL, Ingress) |
| `environments/dev` | 1 réplica |
| `environments/staging` | 2 réplicas |
| `environments/production` | 3 réplicas |
| `argocd/` | ApplicationSet qui crée une application par environnement |

## Promotion d'une version

L'image n'est jamais reconstruite. On change son tag dans `environments/dev`, on vérifie, puis on recopie le
même tag dans `staging` et enfin dans `production` :

```text
dev -> staging -> production
```

```bash
bash promouvoir.sh dev <tag>
bash promouvoir.sh staging <tag>
bash promouvoir.sh production <tag>
```

Le Secret `portfolio-db` est créé directement dans le cluster : aucun mot de passe n'est stocké ici.
