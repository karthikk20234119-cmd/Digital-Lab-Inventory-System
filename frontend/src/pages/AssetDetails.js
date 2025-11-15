import React, { useEffect, useState } from 'react';
import { useParams, useNavigate } from 'react-router-dom';
import {
  Box,
  Typography,
  Paper,
  Grid,
  Button,
  CircularProgress,
  Chip,
  Card,
  CardContent,
  Divider,
} from '@mui/material';
import { Edit as EditIcon, QrCode as QrCodeIcon } from '@mui/icons-material';
import { assetsAPI } from '../api/api';

const AssetDetails = () => {
  const { id } = useParams();
  const navigate = useNavigate();
  const [asset, setAsset] = useState(null);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    fetchAsset();
  }, [id]);

  const fetchAsset = async () => {
    try {
      setLoading(true);
      const response = await assetsAPI.getById(id);
      setAsset(response.data.data);
    } catch (error) {
      console.error('Failed to fetch asset:', error);
    } finally {
      setLoading(false);
    }
  };

  if (loading) {
    return (
      <Box display="flex" justifyContent="center" p={4}>
        <CircularProgress />
      </Box>
    );
  }

  if (!asset) {
    return <Typography>Asset not found</Typography>;
  }

  const getStatusColor = (status) => {
    const colors = {
      Available: 'success',
      Issued: 'warning',
      Maintenance: 'error',
      Disposed: 'default',
    };
    return colors[status] || 'default';
  };

  return (
    <Box>
      <Box display="flex" justifyContent="space-between" alignItems="center" mb={3}>
        <Typography variant="h4">{asset.name}</Typography>
        <Box display="flex" gap={1}>
          <Button
            variant="outlined"
            startIcon={<QrCodeIcon />}
            onClick={() => navigate('/qr-generator')}
          >
            View QR Code
          </Button>
        </Box>
      </Box>

      <Grid container spacing={3}>
        <Grid item xs={12} md={8}>
          <Paper sx={{ p: 3 }}>
            <Typography variant="h6" gutterBottom>
              Asset Information
            </Typography>
            <Divider sx={{ mb: 2 }} />

            <Grid container spacing={2}>
              <Grid item xs={12} sm={6}>
                <Typography variant="body2" color="text.secondary">
                  Asset Code
                </Typography>
                <Typography variant="body1">{asset.assetCode}</Typography>
              </Grid>

              <Grid item xs={12} sm={6}>
                <Typography variant="body2" color="text.secondary">
                  Status
                </Typography>
                <Chip
                  label={asset.status}
                  color={getStatusColor(asset.status)}
                  size="small"
                />
              </Grid>

              <Grid item xs={12} sm={6}>
                <Typography variant="body2" color="text.secondary">
                  Department
                </Typography>
                <Typography variant="body1">
                  {asset.department?.name || 'N/A'}
                </Typography>
              </Grid>

              <Grid item xs={12} sm={6}>
                <Typography variant="body2" color="text.secondary">
                  Category
                </Typography>
                <Typography variant="body1">
                  {asset.category?.name || 'N/A'}
                </Typography>
              </Grid>

              {asset.location && (
                <Grid item xs={12} sm={6}>
                  <Typography variant="body2" color="text.secondary">
                    Location
                  </Typography>
                  <Typography variant="body1">{asset.location}</Typography>
                </Grid>
              )}

              {asset.manufacturer && (
                <Grid item xs={12} sm={6}>
                  <Typography variant="body2" color="text.secondary">
                    Manufacturer
                  </Typography>
                  <Typography variant="body1">{asset.manufacturer}</Typography>
                </Grid>
              )}

              {asset.model && (
                <Grid item xs={12} sm={6}>
                  <Typography variant="body2" color="text.secondary">
                    Model
                  </Typography>
                  <Typography variant="body1">{asset.model}</Typography>
                </Grid>
              )}

              {asset.serialNumber && (
                <Grid item xs={12} sm={6}>
                  <Typography variant="body2" color="text.secondary">
                    Serial Number
                  </Typography>
                  <Typography variant="body1">{asset.serialNumber}</Typography>
                </Grid>
              )}

              {asset.purchaseCost && (
                <Grid item xs={12} sm={6}>
                  <Typography variant="body2" color="text.secondary">
                    Purchase Cost
                  </Typography>
                  <Typography variant="body1">
                    ${parseFloat(asset.purchaseCost).toFixed(2)}
                  </Typography>
                </Grid>
              )}

              {asset.purchaseDate && (
                <Grid item xs={12} sm={6}>
                  <Typography variant="body2" color="text.secondary">
                    Purchase Date
                  </Typography>
                  <Typography variant="body1">
                    {new Date(asset.purchaseDate).toLocaleDateString()}
                  </Typography>
                </Grid>
              )}

              {asset.description && (
                <Grid item xs={12}>
                  <Typography variant="body2" color="text.secondary">
                    Description
                  </Typography>
                  <Typography variant="body1">{asset.description}</Typography>
                </Grid>
              )}
            </Grid>
          </Paper>
        </Grid>

        <Grid item xs={12} md={4}>
          {asset.qrCode && (
            <Paper sx={{ p: 3, mb: 2 }}>
              <Typography variant="h6" gutterBottom>
                QR Code
              </Typography>
              <Box display="flex" justifyContent="center">
                <img
                  src={asset.qrCode}
                  alt={`QR Code for ${asset.name}`}
                  style={{ maxWidth: '100%', height: 'auto' }}
                />
              </Box>
            </Paper>
          )}

          {asset.transactions && asset.transactions.length > 0 && (
            <Paper sx={{ p: 3 }}>
              <Typography variant="h6" gutterBottom>
                Recent Transactions
              </Typography>
              {asset.transactions.map((transaction) => (
                <Card key={transaction.id} sx={{ mb: 1 }}>
                  <CardContent>
                    <Typography variant="body2">
                      {transaction.transactionType} - {transaction.status}
                    </Typography>
                    <Typography variant="caption" color="text.secondary">
                      {new Date(transaction.createdAt).toLocaleDateString()}
                    </Typography>
                  </CardContent>
                </Card>
              ))}
            </Paper>
          )}
        </Grid>
      </Grid>
    </Box>
  );
};

export default AssetDetails;

