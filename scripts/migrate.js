// Applies pending files from ./drizzle over HTTP, which works with both
// Neon Local and Neon Cloud (Neon Local does not support WebSockets).
import { migrate } from 'drizzle-orm/neon-http/migrator';
import { db } from '#config/database.js';

await migrate(db, { migrationsFolder: './drizzle' });
console.log('Migrations are up to date');
