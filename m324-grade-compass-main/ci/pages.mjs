import { writeFileSync } from 'node:fs';

const url = new URL(process.env.API_URL ?? '');
if (url.protocol !== 'https:' || url.username || url.password ||
    url.pathname !== '/' || url.search || url.hash || url.hostname === 'localhost') {
    throw new Error('API_URL muss eine öffentliche HTTPS-Adresse ohne Pfad oder Zugangsdaten sein.');
}
if (!/^[a-zA-Z0-9_.-]+\/[a-zA-Z0-9_.-]+$/.test(process.env.GITHUB_REPOSITORY ?? '')) {
    throw new Error('GITHUB_REPOSITORY fehlt oder ist ungültig.');
}
const config = { production: true, apiUrl: url.origin };
writeFileSync('src/environments/environment.ts', 'export const environment = ' + JSON.stringify(config) + ';\n');
