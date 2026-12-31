import { createApp } from './app/server.mjs';
const server = createApp();
server.listen(Number(process.env.PORT || 8080), '0.0.0.0', () => console.log('Listening on', server.address().port));
process.once('SIGTERM', () => {
  server.drain();
  setTimeout(() => server.close(), 5000);
});
