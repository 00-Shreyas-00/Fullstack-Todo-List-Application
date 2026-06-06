// Require the Dotenv Library
require("dotenv").config();

// Development Environment
const development = {
	name: 'development',
	db: 'mongodb://localhost:27017/todo_development',
	db_name: process.env.DB_NAME_DEVELOPMENT,
	deployment: process.env.DEPLOYMENT || 'local',
};

// Production Environment
const production = {
	name: 'production',
	db: process.env.DB_URI || 'mongodb://localhost:27017/todo_development',
	db_name: process.env.DB_NAME,
	deployment: process.env.DEPLOYMENT || 'local',
};

// Safely map the config string without eval()
const configs = { development, production };
module.exports = configs[process.env.ENVIRONMENT] || development;
