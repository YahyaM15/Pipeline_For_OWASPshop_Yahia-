# 🛡️ DevSecOps Pipeline — OWASP Juice Shop sur Kubernetes

[![CI/CD Pipeline](https://github.com/YahyaM15/Pipeline_For_OWASPshop_Yahia-/actions/workflows/pipeline.yaml/badge.svg)](https://github.com/YahyaM15/Pipeline_For_OWASPshop_Yahia-/actions)
![Docker Image](https://img.shields.io/badge/Docker%20Hub-yahiam%2Fjuice--shop-blue?logo=docker)
![Kubernetes](https://img.shields.io/badge/Orchestration-Minikube-326CE5?logo=kubernetes)
![Security](https://img.shields.io/badge/Security-Semgrep%20%7C%20Trivy-red?logo=shield)
![License](https://img.shields.io/badge/License-MIT-lightgrey)

**Auteur :** Morabet Yahia
**Dépôt GitHub :** [Pipeline_For_OWASPshop_Yahia-](https://github.com/YahyaM15/Pipeline_For_OWASPshop_Yahia-)
**Registre Docker Hub :** `yahiam/juice-shop:latest`

---

## 📑 Sommaire

- [1. Présentation du Projet](#1-présentation-du-projet)
- [2. Stack Technique & Outils](#2-stack-technique--outils)
- [3. Architecture du Pipeline CI/CD](#3-architecture-du-pipeline-cicd)
- [4. Arborescence du Projet](#4-arborescence-du-projet)
- [5. Démarrage Rapide](#5-démarrage-rapide)
- [6. Approche Sécurité](#6-approche-sécurité)
- [7. Pistes d'Amélioration](#7-pistes-daméliration)
- [8. Contact](#8-contact)

---

## 1. Présentation du Projet

Ce projet a pour objectif la mise en place d'une chaîne d'intégration et de déploiement continus (**DevSecOps**) complète pour la sécurisation, la conteneurisation et l'orchestration de l'application web **OWASP Juice Shop**.

L'approche vise à **automatiser les contrôles de sécurité à chaque étape du pipeline CI/CD** (*Shifting Left Security*), tout en garantissant un hardening strict de l'image Docker et un déploiement résilient sur un cluster **Kubernetes (Minikube)**.

> 💡 OWASP Juice Shop est une application volontairement vulnérable, utilisée ici comme cible réaliste pour démontrer une chaîne DevSecOps de bout en bout : du code source jusqu'au déploiement en conteneur orchestré.

---

## 2. Stack Technique & Outils

| Domaine | Technologie / Outil | Usage |
| :--- | :--- | :--- |
| **CI/CD** | GitHub Actions | Automatisation des workflows de Build, Test & Scan |
| **SAST** | Semgrep | Analyse statique du code source |
| **SCA & Secrets** | Trivy | Détection de clés privées / secrets & vulnérabilités de dépendances |
| **Container Scan** | Trivy Image Scan | Analyse des vulnérabilités de l'image Docker |
| **Conteneurisation** | Docker (`node:22-alpine`) | Multi-stage build & exécution en utilisateur non-root (`node`) |
| **Registre** | Docker Hub | Stockage de l'image validée (`yahiam/juice-shop`) |
| **Orchestration** | Kubernetes (Minikube) | Déploiement local, gestion du cycle de vie des Pods & Services |

---

## 3. Architecture du Pipeline CI/CD

```text
[ Git Push / PR ]
       │
       ├──► 1. SAST (Semgrep Code Scan) ───────► Analyse statique du code source
       ├──► 2. SCA & Secrets (Trivy Scan) ─────► Détection de dépendances vulnérables & clés hardcodées
       ├──► 3. Docker Build ───────────────────► Construction de l'image durcie (node:22-alpine)
       ├──► 4. Trivy Image Scan ───────────────► Audit de vulnérabilités système & paquets OS
       ├──► 5. Push to Registry ───────────────► Publication sur Docker Hub (yahiam/juice-shop:latest)
       └──► 6. Local K8s Deployment ───────────► Orchestration & exposition via Minikube (NodePort)
```

Chaque étape du pipeline agit comme une porte de contrôle : si un scan échoue (vulnérabilité critique, secret détecté), le pipeline s'arrête avant d'atteindre l'étape de publication de l'image.

---

## 4. Arborescence du Projet

```text
DevSecOps-Pipeline-Yahia/
├── .github/
│   └── workflows/
│       └── pipeline.yaml               # Définition du workflow GitHub Actions
├── k8s/
│   ├── deployment.yaml                 # Manifeste Deployment Kubernetes
│   └── service.yaml                    # Manifeste Service Kubernetes (NodePort)
├── .dockerignore                       # Fichier d'exclusion de build Docker
├── Dockerfile                          # Fichier de build Docker durci
├── LEARNINGS.md                        # Documentation des pannes techniques & résolutions
└── README.md                           # Documentation principale
```

---

## 5. Démarrage Rapide

### Prérequis

- Docker
- Minikube + kubectl
- Un compte Docker Hub (si vous souhaitez pousser votre propre image)

### Lancer l'image en local (Docker)

```bash
docker build -t yahiam/juice-shop:latest .
docker run -p 3000:3000 yahiam/juice-shop:latest
```

### Déployer sur Kubernetes (Minikube)

```bash
minikube start
kubectl apply -f k8s/deployment.yaml
kubectl apply -f k8s/service.yaml
minikube service juice-shop-service --url
```

---

## 6. Approche Sécurité

- **Shift Left Security** : les scans (Semgrep, Trivy) sont exécutés dès le push/PR, avant tout build ou déploiement.
- **Image durcie** : build multi-stage, dépendances de production uniquement (`--omit=dev`), exécution avec un utilisateur non-root (`node`).
- **Aucune version `latest` non maîtrisée** pour l'image de base — version explicite figée (`node:22-alpine`).
- **Scan post-build** : l'image Docker finale est elle-même auditée (paquets OS, CVE connues) avant d'être poussée sur le registre.

---

## 7. Pistes d'Amélioration

- [ ] Passage à une image `distroless` pour réduire davantage la surface d'attaque.
- [ ] Signature des images (Cosign / Sigstore) avant publication sur Docker Hub.
- [ ] Ajout d'un scan DAST (ex: OWASP ZAP) sur l'environnement déployé.
- [ ] Migration du déploiement local (Minikube) vers un cluster cloud (EKS/GKE).

---

## 8. Contact

**Morabet Yahia**
📎 GitHub : [@YahyaM15](https://github.com/YahyaM15)
📂 Projet : [Pipeline_For_OWASPshop_Yahia-](https://github.com/YahyaM15/Pipeline_For_OWASPshop_Yahia-)