#!/usr/bin/env node
const fs = require('fs')
const path = require('path')
const { Pool } = require('pg')
require('dotenv').config({ path: path.resolve(__dirname, '../.env') });

const dir = path.join(__dirname, 'migrations')

async function main() {
  const pool = new Pool({ connectionString: process.env.DATABASE_URL })
  await pool.query(`
    CREATE TABLE IF NOT EXISTS _migrations (
      id serial PRIMARY KEY,
      name text UNIQUE NOT NULL,
      run_at timestamptz NOT NULL DEFAULT now()
    );
  `)

  const files = fs.readdirSync(dir).filter(f => f.endsWith('.sql')).sort()
  for (const f of files) {
    const name = f
    const done = await pool.query('SELECT 1 FROM _migrations WHERE name=$1', [name])
    if (done.rowCount) continue
    const sql = fs.readFileSync(path.join(dir, f), 'utf8')
    console.log('Applying', name)
    await pool.query('BEGIN')
    try {
      await pool.query(sql)
      await pool.query('INSERT INTO _migrations(name) VALUES ($1)', [name])
      await pool.query('COMMIT')
    } catch (e) {
      await pool.query('ROLLBACK')
      throw e
    }
  }
  await pool.end()
}

main().catch(e => {
  console.error(e)
  process.exit(1)
})
