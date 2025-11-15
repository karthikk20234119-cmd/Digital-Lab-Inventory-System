# Deployment Guide

This guide covers deployment of the Digital Lab Inventory System to production environments.

## Prerequisites

- Docker and Docker Compose installed
- PostgreSQL 14+ (or use Docker)
- Node.js 18+ (for local development)
- Domain name (for production)
- SSL certificate (for HTTPS)
- Cloud account (AWS/GCP/Azure)

## Local Deployment

### Using Docker Compose

1. **Clone repository**:
```bash
git clone <repository-url>
cd digital-lab-inventory-system
```

2. **Configure environment variables**:
```bash
# Backend
cd backend
cp .env.example .env
# Edit .env with your configuration

# Frontend
cd ../frontend
cp .env.example .env
# Edit .env with your API URL
```

3. **Start services**:
```bash
cd ..
docker-compose up -d
```

4. **Run database migrations**:
```bash
docker-compose exec backend npm run migrate
```

5. **Seed initial data**:
```bash
docker-compose exec backend npm run seed
```

6. **Access application**:
- Frontend: http://localhost:3000
- Backend API: http://localhost:5000/api
- Database: localhost:5432

## AWS Deployment

### 1. EC2 Instance Setup

1. **Launch EC2 instance**:
   - AMI: Ubuntu Server 20.04 LTS
   - Instance type: t3.medium (or larger)
   - Storage: 20GB minimum
   - Security groups: Open ports 22, 80, 443, 5000

2. **Connect to instance**:
```bash
ssh -i your-key.pem ubuntu@your-ec2-ip
```

3. **Install Docker**:
```bash
sudo apt update
sudo apt install -y docker.io docker-compose
sudo usermod -aG docker ubuntu
```

4. **Clone and deploy**:
```bash
git clone <repository-url>
cd digital-lab-inventory-system
docker-compose up -d
```

### 2. RDS Setup

1. **Create RDS PostgreSQL instance**:
   - Engine: PostgreSQL 14
   - Instance class: db.t3.medium
   - Storage: 20GB
   - Multi-AZ: Enabled (for production)

2. **Update backend .env**:
```env
DB_HOST=your-rds-endpoint.amazonaws.com
DB_PORT=5432
DB_NAME=lab_inventory_db
DB_USER=your_username
DB_PASSWORD=your_password
DB_SSL=true
```

### 3. S3 Setup (for file uploads)

1. **Create S3 bucket**:
   - Bucket name: lab-inventory-uploads
   - Region: Same as EC2 instance
   - Enable versioning

2. **Configure backend .env**:
```env
AWS_ACCESS_KEY_ID=your_access_key
AWS_SECRET_ACCESS_KEY=your_secret_key
AWS_REGION=us-east-1
AWS_S3_BUCKET=lab-inventory-uploads
```

### 4. Nginx Configuration

1. **Install Nginx**:
```bash
sudo apt install -y nginx
```

2. **Configure Nginx** (see `nginx/nginx.conf`)

3. **Setup SSL with Let's Encrypt**:
```bash
sudo apt install -y certbot python3-certbot-nginx
sudo certbot --nginx -d yourdomain.com
```

### 5. Domain Configuration

1. **Point domain to EC2 IP**:
   - A record: yourdomain.com → EC2 IP
   - CNAME: www.yourdomain.com → yourdomain.com

2. **Update frontend .env**:
```env
REACT_APP_API_URL=https://api.yourdomain.com/api
```

## GCP Deployment

### 1. Compute Engine Setup

1. **Create VM instance**:
   - Machine type: e2-medium
   - Boot disk: Ubuntu 20.04 LTS, 20GB
   - Firewall: Allow HTTP/HTTPS traffic

2. **Install Docker**:
```bash
# Same as AWS
```

### 2. Cloud SQL Setup

1. **Create Cloud SQL instance**:
   - Database version: PostgreSQL 14
   - Machine type: db-f1-micro (development)
   - Storage: 10GB

2. **Configure connection**:
   - Use Cloud SQL Proxy or Private IP
   - Update backend .env with connection details

### 3. Cloud Storage Setup

1. **Create bucket**:
   - Storage class: Standard
   - Location: Same as Compute Engine

2. **Configure backend .env**:
```env
AWS_ACCESS_KEY_ID=your_gcp_key
AWS_SECRET_ACCESS_KEY=your_gcp_secret
# Use GCS-compatible API
```

## Environment Variables

### Production Environment Variables

**Backend (.env)**:
```env
NODE_ENV=production
PORT=5000
DB_HOST=your-db-host
DB_PORT=5432
DB_NAME=lab_inventory_db
DB_USER=your_db_user
DB_PASSWORD=your_db_password
DB_SSL=true
JWT_SECRET=your-very-long-secret-key-32-characters-minimum
JWT_REFRESH_SECRET=your-very-long-refresh-secret-32-characters-minimum
SENDGRID_API_KEY=your_sendgrid_key
EMAIL_FROM=noreply@yourdomain.com
TWILIO_ACCOUNT_SID=your_twilio_sid
TWILIO_AUTH_TOKEN=your_twilio_token
TWILIO_PHONE_NUMBER=+1234567890
AWS_ACCESS_KEY_ID=your_aws_key
AWS_SECRET_ACCESS_KEY=your_aws_secret
AWS_REGION=us-east-1
AWS_S3_BUCKET=lab-inventory-uploads
FRONTEND_URL=https://yourdomain.com
QR_CODE_SECRET=your_qr_secret
```

**Frontend (.env)**:
```env
REACT_APP_API_URL=https://api.yourdomain.com/api
REACT_APP_ENABLE_PWA=true
```

## Security Checklist

- [ ] Change all default passwords
- [ ] Use strong JWT secrets (32+ characters)
- [ ] Enable HTTPS/SSL
- [ ] Configure CORS properly
- [ ] Set up firewall rules
- [ ] Enable database SSL
- [ ] Use environment variables for secrets
- [ ] Enable rate limiting
- [ ] Set up backup strategy
- [ ] Configure log rotation
- [ ] Enable monitoring/alerting
- [ ] Regular security updates

## Monitoring

### 1. Application Monitoring

- Use PM2 for process management:
```bash
npm install -g pm2
pm2 start src/server.js --name lab-inventory-backend
pm2 startup
pm2 save
```

### 2. Database Monitoring

- Enable PostgreSQL slow query log
- Monitor connection pool usage
- Set up database backups

### 3. Logging

- Configure Winston log levels
- Set up log aggregation (CloudWatch, Stackdriver)
- Rotate logs regularly

## Backup Strategy

1. **Database Backups**:
```bash
# Automated daily backup
pg_dump lab_inventory_db > backup_$(date +%Y%m%d).sql
```

2. **File Backups**:
- Use S3 versioning for uploads
- Regular snapshot of EC2/Compute Engine

3. **Backup Retention**:
- Daily backups: 30 days
- Weekly backups: 12 weeks
- Monthly backups: 12 months

## Scaling

### Horizontal Scaling

1. **Load Balancer**: Use Application Load Balancer (ALB)
2. **Multiple Instances**: Run multiple backend instances
3. **Database**: Use read replicas for read-heavy operations

### Vertical Scaling

1. **Increase instance size**: Upgrade EC2/Compute Engine instance
2. **Database**: Upgrade RDS/Cloud SQL instance class
3. **Storage**: Increase disk size

## Troubleshooting

### Common Issues

1. **Database Connection Failed**:
   - Check security groups/firewall rules
   - Verify database credentials
   - Check database endpoint

2. **CORS Errors**:
   - Update FRONTEND_URL in backend .env
   - Check CORS configuration

3. **Upload Failed**:
   - Verify S3 credentials
   - Check bucket permissions
   - Verify upload directory exists

4. **JWT Token Expired**:
   - Check token expiration settings
   - Verify refresh token mechanism

## Support

For deployment issues, check:
- Application logs: `docker-compose logs backend`
- Database logs: Check RDS/Cloud SQL logs
- Nginx logs: `/var/log/nginx/error.log`

## Additional Resources

- [Docker Documentation](https://docs.docker.com/)
- [AWS Documentation](https://docs.aws.amazon.com/)
- [GCP Documentation](https://cloud.google.com/docs)
- [Nginx Documentation](https://nginx.org/en/docs/)

