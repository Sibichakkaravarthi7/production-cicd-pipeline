FROM node:24-alpine
WORKDIR /srv
COPY app ./app
COPY main.mjs .
ARG REVISION=local
ENV REVISION=$REVISION NODE_ENV=production
USER node
EXPOSE 8080
CMD ["node","main.mjs"]
