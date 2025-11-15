import React, { useState } from 'react';
import {
  Box,
  Typography,
  TextField,
  Button,
  Paper,
  Grid,
  CircularProgress,
  Alert,
} from '@mui/material';
import { QRCodeSVG } from 'qrcode.react';
import { assetsAPI } from '../api/api';

const QRGenerator = () => {
  const [assetCode, setAssetCode] = useState('');
  const [asset, setAsset] = useState(null);
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState(null);

  const handleSearch = async () => {
    if (!assetCode) {
      setError('Please enter an asset code');
      return;
    }

    try {
      setLoading(true);
      setError(null);
      const response = await assetsAPI.getAll({ search: assetCode });
      
      if (response.data.data.length > 0) {
        const foundAsset = response.data.data[0];
        setAsset(foundAsset);
      } else {
        setError('Asset not found');
        setAsset(null);
      }
    } catch (err) {
      setError(err.response?.data?.message || 'Failed to fetch asset');
      setAsset(null);
    } finally {
      setLoading(false);
    }
  };

  const handleDownload = () => {
    if (asset?.qrCode) {
      const link = document.createElement('a');
      link.href = asset.qrCode;
      link.download = `qr-${asset.assetCode}.png`;
      link.click();
    }
  };

  return (
    <Box>
      <Typography variant="h4" gutterBottom>
        QR Code Generator
      </Typography>

      <Paper sx={{ p: 3, mt: 2 }}>
        <Box display="flex" gap={2} mb={3}>
          <TextField
            label="Asset Code"
            value={assetCode}
            onChange={(e) => setAssetCode(e.target.value)}
            fullWidth
            onKeyPress={(e) => e.key === 'Enter' && handleSearch()}
          />
          <Button
            variant="contained"
            onClick={handleSearch}
            disabled={loading}
            sx={{ minWidth: 120 }}
          >
            {loading ? <CircularProgress size={24} /> : 'Search'}
          </Button>
        </Box>

        {error && (
          <Alert severity="error" sx={{ mb: 2 }}>
            {error}
          </Alert>
        )}

        {asset && (
          <Grid container spacing={3}>
            <Grid item xs={12} md={6}>
              <Box
                display="flex"
                flexDirection="column"
                alignItems="center"
                gap={2}
              >
                {asset.qrCode ? (
                  <Box>
                    <img
                      src={asset.qrCode}
                      alt={`QR Code for ${asset.name}`}
                      style={{ maxWidth: '100%', height: 'auto' }}
                    />
                    <Button
                      variant="outlined"
                      onClick={handleDownload}
                      sx={{ mt: 2 }}
                      fullWidth
                    >
                      Download QR Code
                    </Button>
                  </Box>
                ) : (
                  <QRCodeSVG
                    value={asset.id}
                    size={256}
                    level="M"
                    includeMargin={true}
                  />
                )}
              </Box>
            </Grid>
            <Grid item xs={12} md={6}>
              <Typography variant="h6" gutterBottom>
                Asset Information
              </Typography>
              <Typography variant="body1">
                <strong>Name:</strong> {asset.name}
              </Typography>
              <Typography variant="body1">
                <strong>Code:</strong> {asset.assetCode}
              </Typography>
              <Typography variant="body1">
                <strong>Status:</strong> {asset.status}
              </Typography>
              {asset.department && (
                <Typography variant="body1">
                  <strong>Department:</strong> {asset.department.name}
                </Typography>
              )}
              {asset.category && (
                <Typography variant="body1">
                  <strong>Category:</strong> {asset.category.name}
                </Typography>
              )}
            </Grid>
          </Grid>
        )}
      </Paper>
    </Box>
  );
};

export default QRGenerator;

