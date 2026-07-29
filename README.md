# 🛡️ DevSecOps Pipeline — OWASP Juice Shop sur Kubernetes

[![CI/CD GitHub Actions](https://github.com/YahyaM15/Pipeline_For_OWASPshop_Yahia-/actions/workflows/pipeline.yaml/badge.svg)](https://github.com/YahyaM15/Pipeline_For_OWASPshop_Yahia-/actions/workflows/pipeline.yaml)
[![Docker Hub](https://img.shields.io/badge/Docker%20Hub-yahiam%2Fjuice--shop-2496ED?logo=docker&logoColor=white)](https://hub.docker.com/r/yahiam/juice-shop)
[![Kubernetes](https://img.shields.io/badge/Kubernetes-Minikube-326CE5?logo=kubernetes&logoColor=white)](https://minikube.sigs.k8s.io/)
[![Security](https://img.shields.io/badge/Security-Semgrep%20%7C%20Trivy-CB2431?logo=shield&logoColor=white)](.github/workflows/pipeline.yaml)

**Auteur :** Morabet Yahia · **GitHub :** [@YahyaM15](https://github.com/YahyaM15) · **Docker Hub :** [`yahiam/juice-shop`](https://hub.docker.com/r/yahiam/juice-shop)

> Une chaîne DevSecOps de bout en bout qui automatise l’analyse de sécurité, la conteneurisation, la publication et le déploiement Kubernetes d’OWASP Juice Shop.

## 📚 Sommaire

- [Présentation & contexte](#-présentation--contexte)
- [Stack technique](#-stack-technique)
- [Architecture du pipeline CI/CD](#-architecture-du-pipeline-cicd)
- [Arborescence du dépôt](#-arborescence-du-dépôt)
- [Hardening & sécurisation du conteneur](#-hardening--sécurisation-du-conteneur)
- [Preuves d’exécution & captures d’écran](#-preuves-dexécution--captures-décran)
- [Guide de démarrage rapide](#-guide-de-démarrage-rapide)
- [Synthèse des problèmes & résolutions](#-synthèse-des-problèmes--résolutions)
- [Roadmap](#-roadmap)
- [Contact & liens](#-contact--liens)

## 🎯 Présentation & contexte

Ce projet industrialise le cycle de livraison d’une application web en appliquant les pratiques **DevSecOps** : les contrôles de sécurité sont rapprochés du code source, l’application est construite dans une image Docker reproductible, puis déployée sur un cluster Kubernetes local avec Minikube.

La problématique traitée est simple : détecter tôt les risques de sécurité et éviter qu’un artefact non analysé atteigne l’environnement d’exécution. Cette démarche, appelée **Shift Left Security**, intègre les vérifications SAST, SCA/Secrets et de vulnérabilités d’image directement dans le pipeline CI/CD plutôt qu’en toute fin de livraison.

L’application cible est **OWASP Juice Shop 20.1.1**, une application Node.js/TypeScript avec frontend Angular, volontairement vulnérable et conçue pour l’apprentissage de la sécurité web. Elle est uniquement utilisée ici comme support pédagogique et de validation technique : elle ne doit jamais être exposée sur Internet ni employée en production.

## 🧰 Stack technique

| Domaine | Outil / technologie | Usage exact |
| --- | --- | --- |
| CI/CD | GitHub Actions | Déclenchement sur `push`, pull request vers `main` et exécution manuelle ; orchestration de l’ensemble du pipeline. |
| SAST | Semgrep (`p/default`) | Analyse statique du code source afin d’identifier des patterns à risque. |
| SCA & Secrets | Trivy FS | Scan du dépôt et de ses dépendances, avec remontée des résultats `HIGH` et `CRITICAL`. |
| Container Scan | Trivy Image | Analyse de l’image Docker construite avant publication sur le registre. |
| Conteneurisation | Docker, `node:22-alpine` | Build multi-étapes de Juice Shop et exécution sur une image Alpine compacte. |
| Registre | Docker Hub | Publication de l’image `yahiam/juice-shop:latest`. |
| Orchestration K8s | Kubernetes / Minikube | Exécution du workload via un `Deployment` et exposition via un `Service` NodePort. |

## 🔄 Architecture du pipeline CI/CD

```text
┌─────────────────────────────┐
│ Git push / Pull Request     │
│ vers main                   │
└──────────────┬──────────────┘
               ▼
┌─────────────────────────────┐
│ 1. Checkout du dépôt        │
└──────────────┬──────────────┘
               ▼
┌─────────────────────────────┐
│ 2. Semgrep (SAST)           │
│    Analyse statique         │
└──────────────┬──────────────┘
               ▼
┌─────────────────────────────┐
│ 3. Trivy FS (SCA / secrets) │
│    Dépendances et fichiers  │
└──────────────┬──────────────┘
               ▼
┌─────────────────────────────┐
│ 4. Docker build             │
│    yahiam/juice-shop:latest │
└──────────────┬──────────────┘
               ▼
┌─────────────────────────────┐
│ 5. Trivy Image              │
│    CVE de l’image finale    │
└──────────────┬──────────────┘
               ▼
┌─────────────────────────────┐
│ 6. Push Docker Hub          │
└──────────────┬──────────────┘
               ▼
┌─────────────────────────────┐
│ 7. kubectl apply / Minikube │
│    Deployment + NodePort    │
└─────────────────────────────┘
```

### Quality Gate

Un **quality gate** constitue une porte de décision entre deux étapes : toute vulnérabilité ou tout secret non accepté doit interrompre le pipeline, empêchant ainsi le push de l’image et son déploiement. Dans une configuration de production, Semgrep ne doit pas utiliser `continue-on-error` et Trivy doit retourner `exit-code: '1'` pour les sévérités retenues.

**État actuel du dépôt :** les scans sont bien exécutés et visibles dans les logs, mais ils restent volontairement **non bloquants** (`continue-on-error: true` pour Semgrep et `exit-code: '0'` pour Trivy). Ce choix permet de démontrer les détections sur une application délibérément vulnérable. La transformation vers un quality gate bloquant est détaillée dans la [roadmap](#-roadmap).

## 🗂️ Arborescence du dépôt

```text
DevSecOps-Pipeline-Yahia/
├── .github/
│   └── workflows/
│       └── pipeline.yaml              # Pipeline GitHub Actions : scans, build, push Docker Hub
├── app/                               # Code source complet d’OWASP Juice Shop
│   ├── frontend/                      # Application Angular (UI, services et tests frontend)
│   ├── routes/                        # Routes et API Express
│   ├── models/                        # Modèles de données Sequelize
│   ├── lib/                           # Utilitaires et logique serveur
│   ├── data/                          # Jeux de données, challenges et configurations statiques
│   ├── config/                        # Configurations YAML de l’application
│   ├── test/                          # Tests unitaires serveur, API et E2E
│   ├── monitoring/                    # Tableau de bord Grafana
│   ├── uploads/                       # Répertoire d’uploads, inscriptible à l’exécution
│   ├── app.ts / server.ts             # Points d’entrée de l’application
│   ├── package.json                   # Dépendances et scripts npm (build, test, lint)
│   └── LICENSE                        # Licence MIT du projet OWASP Juice Shop
├── k8s/
│   ├── deployement.yaml               # Deployment : image, ressources et volume de logs
│   └── service.yaml                   # Service NodePort : exposition du port 3000
├── Docs/
│   ├── Faille-RSA.jpeg                # Preuve de détection d’un secret par Trivy
│   ├── ArborescenceProjet.jpeg        # Arborescence visualisée dans VS Code
│   ├── image Dockerhub.jpeg           # Image publiée dans le registre Docker Hub
│   ├── SuccesPodsquitourne.jpeg       # Pod Kubernetes en état Running et service Minikube
│   ├── Appli_Fonctionel.jpeg          # Application accessible dans le navigateur
│   └── MinikubeCluster.jpeg           # Ressources Minikube supervisées dans Docker Desktop
├── Dockerfile                         # Image Docker multi-étapes basée sur Node 22 Alpine
├── .dockerignore                      # Exclusion des artefacts inutiles du contexte de build
├── LEARNINGS.md                       # Journal des apprentissages et incidents techniques
└── README.md                          # Documentation technique et guide d’exploitation
```

## 🔐 Hardening & sécurisation du conteneur

Le [`Dockerfile`](Dockerfile) applique les mesures suivantes :

- **Utilisateur non-root :** le runtime s’exécute avec `USER node`, limitant les conséquences d’une compromission du processus applicatif.
- **Image de base Alpine :** les étapes `builder` et `runner` utilisent `node:22-alpine`, une base Linux plus compacte qu’une image généraliste.
- **Build multi-étapes :** la compilation est séparée de l’étape d’exécution afin de structurer la fabrication de l’artefact.
- **Isolation du contexte de build :** [`.dockerignore`](.dockerignore) exclut notamment `.git`, les `node_modules`, `dist`, `tmp` et `.vscode` du contexte envoyé à Docker.
- **Prévention de scripts non souhaités au runtime :** l’installation de l’étape finale utilise `npm install --ignore-scripts --legacy-peer-deps`.
- **Permissions explicites :** `/app/logs`, `/app/data` et `/app/uploads` sont créés et attribués à `node` avant le changement d’utilisateur, ce qui évite les erreurs d’écriture à l’exécution.
- **Exposition minimale :** seul le port applicatif `3000` est déclaré.
- **Logs isolés dans Kubernetes :** un volume `emptyDir` est monté sur `/app/logs`, évitant le blocage lié aux permissions du système de fichiers du conteneur. Ce volume reste éphémère par conception.

## 📸 Preuves d’exécution & captures d’écran

### 🔎 Détection de secret — Trivy FS

![Trivy détecte une clé privée RSA dans le dépôt](Docs/Faille-RSA.jpeg)

*Le scan Trivy révèle la présence d’une clé privée RSA dans le périmètre analysé. Cette détection illustre l’intérêt d’un contrôle SCA/Secrets exécuté très tôt dans le pipeline.*

### 🧭 Arborescence du projet dans VS Code

![Arborescence du projet dans VS Code](Docs/ArborescenceProjet.jpeg)

*Vue de la structure du dépôt et de ses composants d’infrastructure, de pipeline et d’application.*

### 📦 Image publiée dans Docker Hub

![Image yahiam/juice-shop disponible dans Docker Hub](Docs/image%20Dockerhub.jpeg)

*L’image `yahiam/juice-shop:latest` est disponible dans le registre Docker Hub après l’étape de publication.*

### ☸️ Pod Kubernetes opérationnel

![Pod Juice Shop en état 1/1 Running et exposition du service Minikube](Docs/SuccesPodsquitourne.jpeg)

*Le Pod atteint l’état `1/1 Running`; Minikube fournit l’URL d’accès au service `juice-shop-service`.*

### 🌐 Application web accessible

![OWASP Juice Shop affiché dans le navigateur](Docs/Appli_Fonctionel.jpeg)

*Validation fonctionnelle : l’application est accessible dans le navigateur depuis le service exposé par Minikube.*

### 📊 Supervision des ressources Docker Desktop

![Ressources du conteneur Minikube dans Docker Desktop](Docs/MinikubeCluster.jpeg)

*Docker Desktop montre le conteneur Minikube en exécution ainsi que sa consommation CPU et mémoire.*

## 🚀 Guide de démarrage rapide

### Prérequis

- Git ;
- Docker Desktop ou Docker Engine démarré ;
- Minikube et `kubectl` ;
- au minimum 4 Go de RAM disponibles pour Docker/Minikube ;
- Node.js 22+ uniquement si vous souhaitez exécuter ou tester `app/` sans Docker.

### 1. Cloner le dépôt

```bash
git clone https://github.com/YahyaM15/Pipeline_For_OWASPshop_Yahia-.git
cd Pipeline_For_OWASPshop_Yahia-
```

### 2. Construire et lancer l’image localement

```bash
docker build -t yahiam/juice-shop:latest .
docker run --rm -p 3000:3000 yahiam/juice-shop:latest
```

Ouvrez ensuite `http://localhost:3000`.

### 3. Démarrer Minikube et déployer l’application

Dans un second terminal, depuis la racine du dépôt :

```bash
minikube start
kubectl apply -f k8s/deployement.yaml
kubectl apply -f k8s/service.yaml
kubectl get pods -l app=juice-shop
minikube service juice-shop-service --url
```

Accédez à l’URL affichée. Avec le pilote Docker sous Windows, conservez le terminal de `minikube service` ouvert tant que le tunnel est utilisé.

### 4. Vérifier et mettre à jour le déploiement

```bash
kubectl get deployment juice-shop-deployment
kubectl get service juice-shop-service
kubectl logs deployment/juice-shop-deployment
kubectl rollout restart deployment/juice-shop-deployment
kubectl rollout status deployment/juice-shop-deployment
```

## 🧩 Synthèse des problèmes & résolutions

| Incident | Symptôme | Résolution appliquée |
| --- | --- | --- |
| Incompatibilité binaire | Échec de démarrage et `CrashLoopBackOff` dans Kubernetes. | Passage de `node:20-alpine` à `node:22-alpine`, compatible avec la version actuelle de Juice Shop et ses dépendances. |
| Permissions `EACCES` | L’application ne pouvait pas écrire ses données, logs ou uploads sous l’utilisateur non-root. | Création de `/app/logs`, `/app/data` et `/app/uploads`, puis attribution à l’utilisateur `node`; ajout d’un volume `emptyDir` pour les logs Kubernetes. |
| Démarrage de l’application | L’artefact copié ou la commande de démarrage ne correspondaient pas au projet construit. | Copie de l’application depuis le builder et utilisation de `CMD ["npm", "start"]`. |
| Configuration SAST / SCA | Les détections bloquaient les essais de pipeline sur une application volontairement vulnérable. | Configuration temporaire des scans en mode observabilité : Semgrep toléré et Trivy avec code de sortie `0`. |

Consultez [LEARNINGS.md](LEARNINGS.md) pour centraliser l’analyse détaillée des incidents, les causes racines et les retours d’expérience.

## 🗺️ Roadmap

- [ ] Rendre les quality gates réellement bloquants : supprimer `continue-on-error` et utiliser `exit-code: '1'` pour les seuils de sévérité définis.
- [ ] Passer à une image **Distroless** ou réduire davantage l’image finale et ses dépendances runtime.
- [ ] Signer les images avec **Cosign / Sigstore** et vérifier les signatures avant déploiement.
- [ ] Ajouter un scan **DAST OWASP ZAP** dans un environnement de test isolé.
- [ ] Exécuter `npm run lint` et les tests ciblés dans GitHub Actions avant le build Docker.
- [ ] Ajouter des `livenessProbe`, `readinessProbe` et un `securityContext` Kubernetes explicite.
- [ ] Publier des tags immuables basés sur le SHA de commit, en complément de `latest`.
- [ ] Migrer le déploiement local Minikube vers un cluster cloud **EKS** ou **GKE**.

## 📫 Contact & liens

- **Morabet Yahia**
- GitHub : [@YahyaM15](https://github.com/YahyaM15)
- Dépôt : [Pipeline_For_OWASPshop_Yahia-](https://github.com/YahyaM15/Pipeline_For_OWASPshop_Yahia-)
- Image : [Docker Hub — yahiam/juice-shop](https://hub.docker.com/r/yahiam/juice-shop)

L’application OWASP Juice Shop présente dans `app/` est distribuée sous licence MIT ; consultez [`app/LICENSE`](app/LICENSE).
