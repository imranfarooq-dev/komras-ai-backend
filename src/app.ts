import express from 'express';
import dotenv from 'dotenv';
dotenv.config();
import routes from './api/routes';
import path from 'path';

import cors from 'cors';
// import helmet from 'helmet';
import { json } from 'body-parser';
const app = express();
import { v2 as cloudinary } from 'cloudinary';


app.use('/uploads', express.static(path.join(__dirname, 'uploads/assignments')));


app.use(cors({
    // origin: "https://lms-client-hazel.vercel.app",
    origin: true,

    methods: ['GET', 'POST', 'PUT', 'DELETE', 'OPTIONS'],
    allowedHeaders: ['Content-Type', 'Authorization'],
    credentials: true
}));
app.use(json({ limit: '50mb' }));
app.use(express.json({
    limit: "20mb"
}));
const port = process.env.PORT || 4000;

// app.use(helmet());



cloudinary.config({
    cloud_name: process.env.CLOUDINARY_CLOUD_NAME!,
    api_key: process.env.CLOUDINARY_API_KEY!,
    api_secret: process.env.CLOUDINARY_API_SECRET!,
});

app.get('/', (req, res) => {
    res.send('Hello World!');
});

app.get('/health', (req, res) => {
    res.status(200).json({ status: 'ok' });
});



app.use('/api/v1', routes)



const server = app.listen(port, () => {
    console.log(`Server is running on port ${port}`);
});

const shutdown = (signal: string) => {
    console.log(`Received ${signal}, shutting down gracefully`);
    server.close(() => process.exit(0));
    setTimeout(() => process.exit(1), 10000).unref();
};

process.on('SIGTERM', () => shutdown('SIGTERM'));
process.on('SIGINT', () => shutdown('SIGINT'));