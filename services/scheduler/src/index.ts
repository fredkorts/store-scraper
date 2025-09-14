import path from 'path'
import dotenv from 'dotenv'
dotenv.config({ path: path.resolve(__dirname, '../../../.env') })
import { createClient as createRedis } from 'redis'
import pg from 'pg'

async function main() {
  const redis = createRedis({ url: process.env.REDIS_URL })
  await redis.connect()
  console.log('Scheduler connected to Redis')

  const db = new pg.Pool({ connectionString: process.env.DATABASE_URL })
  await db.query('select 1')
  console.log('Scheduler connected to Postgres')

  // We'll add: find due scrapers, XADD to "scrape_jobs"
  setInterval(() => console.log('scheduler tick (wire in logic soon)'), 5000)
}

main().catch(err => {
  console.error(err)
  process.exit(1)
})
