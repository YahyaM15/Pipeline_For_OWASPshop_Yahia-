FROM node:20-alpine AS builder

WORKDIR /app

COPY app/package*.json ./

RUN npm install 
#dépendances de dev, outils de compilation, tests

COPY . .

RUN npm run build 
#on compile le code en JS

FROM node:20-alpine AS runner
WORKDIR /app
 
COPY --chown=node:node package*.json ./
#parceque le package.json appartient au root 

RUN npm install --omit=dev && npm cache clean --force 
#cette option nous permet d'eviter d'importer touts les nodes modules mais seulement ceux primordials pour le fonctionnement de l app + clean le cache npm

COPY --chown=node:node --from=builder /app/dist ./dist
#on copie seulement le projet compile et on change les owner car dans le BUILDER  le user est root ,

USER node

EXPOSE 3000

CMD ["node", "dist/main.js"]