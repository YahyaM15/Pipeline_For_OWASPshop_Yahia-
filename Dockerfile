FROM node:22-alpine AS builder

WORKDIR /app

COPY app/ .

RUN npm install --legacy-peer-deps
#dépendances de dev, outils de compilation, tests

RUN npm run build 
#on compile le code en JS

FROM node:22-alpine AS runner
WORKDIR /app
 
COPY --chown=node:node app/package*.json ./
#parceque le package.json appartient au root 

# --ignore-scripts évite de relancer la compilation du frontend dans l'image finale :
RUN npm install --ignore-scripts --legacy-peer-deps

COPY --chown=node:node --from=builder /app ./
#on copie seulement le projet compile et on change les owner car dans le BUILDER  le user est root ,

# Nécessaire pour éviter les erreurs d'écriture (SQLite / logs / uploads) sous l'utilisateur non-root
RUN mkdir -p /app/logs /app/data /app/uploads && chown -R node:node /app

USER node

EXPOSE 3000

CMD ["npm", "start"]