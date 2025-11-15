import React, { useState, useEffect, useRef } from 'react';
import {
  Box,
  Typography,
  Paper,
  Button,
  Alert,
  CircularProgress,
  Dialog,
  DialogTitle,
  DialogContent,
  DialogActions,
} from '@mui/material';
import { Html5Qrcode } from 'html5-qrcode';
import { assetsAPI } from '../api/api';
import { useNavigate } from 'react-router-dom';

const QRScanner = () => {
  const [result, setResult] = useState(null);
  const [error, setError] = useState(null);
  const [loading, setLoading] = useState(false);
  const [scanning, setScanning] = useState(false);
  const [open, setOpen] = useState(false);
  const scannerRef = useRef(null);
  const html5QrCodeRef = useRef(null);
  const navigate = useNavigate();

  useEffect(() => {
    return () => {
      // Cleanup on unmount
      if (html5QrCodeRef.current) {
        html5QrCodeRef.current.stop().catch(() => {});
      }
    };
  }, []);

  const startScanning = async () => {
    try {
      setError(null);
      setScanning(true);
      
      const html5QrCode = new Html5Qrcode("qr-reader");
      html5QrCodeRef.current = html5QrCode;
      
      await html5QrCode.start(
        { facingMode: "environment" },
        {
          fps: 10,
          qrbox: { width: 250, height: 250 }
        },
        async (decodedText) => {
          // Successfully scanned
          await handleScan(decodedText);
          await html5QrCode.stop();
          setScanning(false);
        },
        (errorMessage) => {
          // Ignore scanning errors
        }
      );
    } catch (err) {
      console.error('QR Scanner Error:', err);
      setError('Failed to access camera. Please ensure camera permissions are granted.');
      setScanning(false);
    }
  };

  const stopScanning = async () => {
    if (html5QrCodeRef.current) {
      try {
        await html5QrCodeRef.current.stop();
        html5QrCodeRef.current.clear();
      } catch (err) {
        console.error('Error stopping scanner:', err);
      }
      html5QrCodeRef.current = null;
    }
    setScanning(false);
  };

  const handleScan = async (data) => {
    if (data) {
      setLoading(true);
      setError(null);
      
      try {
        const response = await assetsAPI.scan({ qrData: data });
        setResult(response.data.data);
        setOpen(true);
      } catch (err) {
        setError(err.response?.data?.message || 'Failed to scan asset');
        setResult(null);
      } finally {
        setLoading(false);
      }
    }
  };

  const handleClose = () => {
    setOpen(false);
    setResult(null);
  };

  const handleViewAsset = () => {
    if (result) {
      navigate(`/assets/${result.id}`);
      setOpen(false);
    }
  };

  return (
    <Box>
      <Typography variant="h4" gutterBottom>
        QR Code Scanner
      </Typography>

      {error && (
        <Alert severity="error" sx={{ mb: 2 }} onClose={() => setError(null)}>
          {error}
        </Alert>
      )}

      <Paper sx={{ p: 3, mt: 2 }}>
        <Typography variant="body1" gutterBottom>
          Point your camera at a QR code to scan an asset
        </Typography>

        <Box
          sx={{
            width: '100%',
            maxWidth: 600,
            margin: 'auto',
            mt: 3,
            display: 'flex',
            flexDirection: 'column',
            alignItems: 'center',
            gap: 2,
          }}
        >
          <Box
            id="qr-reader"
            sx={{
              width: '100%',
              maxWidth: 400,
              aspectRatio: '1/1',
            }}
          />

          {loading && (
            <CircularProgress />
          )}

          <Box display="flex" gap={2}>
            {!scanning ? (
              <Button
                variant="contained"
                onClick={startScanning}
                disabled={loading}
              >
                Start Scanner
              </Button>
            ) : (
              <Button
                variant="contained"
                color="error"
                onClick={stopScanning}
              >
                Stop Scanner
              </Button>
            )}
          </Box>
        </Box>
      </Paper>

      <Dialog open={open} onClose={handleClose} maxWidth="sm" fullWidth>
        <DialogTitle>Asset Scanned Successfully</DialogTitle>
        <DialogContent>
          {result && (
            <Box>
              <Typography variant="h6">{result.name}</Typography>
              <Typography variant="body2" color="text.secondary">
                Code: {result.assetCode}
              </Typography>
              <Typography variant="body2" color="text.secondary">
                Status: {result.status}
              </Typography>
              {result.department && (
                <Typography variant="body2" color="text.secondary">
                  Department: {result.department.name}
                </Typography>
              )}
            </Box>
          )}
        </DialogContent>
        <DialogActions>
          <Button onClick={handleClose}>Close</Button>
          <Button onClick={handleViewAsset} variant="contained">
            View Asset Details
          </Button>
        </DialogActions>
      </Dialog>
    </Box>
  );
};

export default QRScanner;

