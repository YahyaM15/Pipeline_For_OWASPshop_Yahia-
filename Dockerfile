FROM node:20-alpine AS builder

WORKDIR /app

COPY app/ .

RUN npm install --legacy-peer-deps
#dépendances de dev, outils de compilation, tests

COPY app/ .

RUN npm run build 
#on compile le code en JS

FROM node:20-alpine AS runner
WORKDIR /app
 
COPY --chown=node:node app/package*.json ./
#parceque le package.json appartient au root 

# Remplacer la ligne 21 par ceci :
RUN npm install --ignore-scripts --legacy-peer-deps

COPY --chown=node:node --from=builder /app/dist ./dist
#on copie seulement le projet compile et on change les owner car dans le BUILDER  le user est root ,

USER node

EXPOSE 3000

CMD ["node", "dist/main.js"]