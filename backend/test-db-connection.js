// Test database connection
require('dotenv').config();
const { Sequelize } = require('sequelize');

const config = require('./src/config/database.js');
const dbConfig = config.development;

console.log('Testing database connection...');
console.log('Configuration:', {
  host: dbConfig.host,
  port: dbConfig.port,
  database: dbConfig.database,
  username: dbConfig.username,
  password: dbConfig.password ? '***' : 'not set'
});

const sequelize = new Sequelize(
  dbConfig.database,
  dbConfig.username,
  dbConfig.password,
  {
    host: dbConfig.host,
    port: dbConfig.port,
    dialect: dbConfig.dialect,
    logging: console.log,
  }
);

sequelize
  .authenticate()
  .then(() => {
    console.log('\n✅ Database connection successful!');
    console.log('✅ Database:', dbConfig.database);
    console.log('✅ Host:', dbConfig.host);
    console.log('✅ Port:', dbConfig.port);
    process.exit(0);
  })
  .catch((err) => {
    console.error('\n❌ Database connection failed!');
    console.error('Error:', err.message);
    console.error('\nPossible solutions:');
    console.error('1. Ensure PostgreSQL is running');
    console.error('2. Check database credentials in .env file');
    console.error('3. Create database if it doesn\'t exist:');
    console.error(`   psql -U postgres -c "CREATE DATABASE ${dbConfig.database};"`);
    console.error('4. Verify PostgreSQL service:');
    console.error('   Get-Service postgresql*');
    process.exit(1);
  });

