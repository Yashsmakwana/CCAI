import express from 'express';
import cors from 'cors';
import { config } from './config/env';
import jobHunterRoutes from './routes/jobHunter';

const app = express();

app.use(cors());
app.use(express.json());

// Health Check
app.get('/health', (req, res) => {
  res.json({ status: 'OK', service: 'CareerCraft Job Hunter Agent Server' });
});

// Job Hunter API Routes
app.use('/api/job-hunter', jobHunterRoutes);

app.listen(config.port, () => {
  console.log(`====================================================`);
  console.log(`🎯 CareerCraft Job Hunter Agent API & Worker Online `);
  console.log(`   Port: http://localhost:${config.port}`);
  console.log(`====================================================`);
});
