import React, { useState, useEffect } from 'react';
import {
  Box,
  Typography,
  Paper,
  TextField,
  Button,
  Grid,
  Tabs,
  Tab,
  Alert,
  CircularProgress,
  MenuItem,
} from '@mui/material';
import { QrCodeScanner as QrCodeScannerIcon } from '@mui/icons-material';
import { transactionsAPI, assetsAPI, usersAPI } from '../api/api';
import { useAuth } from '../context/AuthContext';

const IssueReturn = () => {
  const [tab, setTab] = useState(0);
  const [assetCode, setAssetCode] = useState('');
  const [asset, setAsset] = useState(null);
  const [userId, setUserId] = useState('');
  const [expectedReturnDate, setExpectedReturnDate] = useState('');
  const [transactionId, setTransactionId] = useState('');
  const [condition, setCondition] = useState('Good');
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState(null);
  const [success, setSuccess] = useState(null);
  const { user } = useAuth();

  const handleSearchAsset = async () => {
    if (!assetCode) {
      setError('Please enter an asset code');
      return;
    }

    try {
      setLoading(true);
      setError(null);
      const response = await assetsAPI.getAll({ search: assetCode });
      
      if (response.data.data.length > 0) {
        setAsset(response.data.data[0]);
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

  const handleIssue = async () => {
    if (!asset || !userId) {
      setError('Please select asset and user');
      return;
    }

    try {
      setLoading(true);
      setError(null);
      await transactionsAPI.issue({
        assetId: asset.id,
        issuedTo: userId,
        expectedReturnDate: expectedReturnDate || null,
      });
      setSuccess('Asset issued successfully');
      setAsset(null);
      setAssetCode('');
      setUserId('');
      setExpectedReturnDate('');
    } catch (err) {
      setError(err.response?.data?.message || 'Failed to issue asset');
    } finally {
      setLoading(false);
    }
  };

  const handleReturn = async () => {
    if (!transactionId) {
      setError('Please enter transaction ID');
      return;
    }

    try {
      setLoading(true);
      setError(null);
      await transactionsAPI.return({
        transactionId,
        condition,
      });
      setSuccess('Asset returned successfully');
      setTransactionId('');
      setCondition('Good');
    } catch (err) {
      setError(err.response?.data?.message || 'Failed to return asset');
    } finally {
      setLoading(false);
    }
  };

  return (
    <Box>
      <Typography variant="h4" gutterBottom>
        Issue / Return Assets
      </Typography>

      <Paper sx={{ p: 3, mt: 2 }}>
        <Tabs value={tab} onChange={(e, newValue) => setTab(newValue)} sx={{ mb: 3 }}>
          <Tab label="Issue Asset" />
          <Tab label="Return Asset" />
        </Tabs>

        {error && (
          <Alert severity="error" sx={{ mb: 2 }} onClose={() => setError(null)}>
            {error}
          </Alert>
        )}

        {success && (
          <Alert severity="success" sx={{ mb: 2 }} onClose={() => setSuccess(null)}>
            {success}
          </Alert>
        )}

        {tab === 0 && (
          <Grid container spacing={3}>
            <Grid item xs={12}>
              <TextField
                label="Asset Code"
                value={assetCode}
                onChange={(e) => setAssetCode(e.target.value)}
                fullWidth
                InputProps={{
                  endAdornment: (
                    <Button
                      startIcon={<QrCodeScannerIcon />}
                      onClick={() => window.location.href = '/scanner'}
                    >
                      Scan
                    </Button>
                  ),
                }}
              />
              <Button
                variant="outlined"
                onClick={handleSearchAsset}
                disabled={loading}
                sx={{ mt: 1 }}
              >
                {loading ? <CircularProgress size={24} /> : 'Search Asset'}
              </Button>
            </Grid>

            {asset && (
              <>
                <Grid item xs={12}>
                  <Paper sx={{ p: 2, bgcolor: 'background.default' }}>
                    <Typography variant="subtitle1">
                      <strong>Asset:</strong> {asset.name} ({asset.assetCode})
                    </Typography>
                    <Typography variant="body2" color="text.secondary">
                      Status: {asset.status}
                    </Typography>
                  </Paper>
                </Grid>

                <Grid item xs={12} md={6}>
                  <TextField
                    label="User Email"
                    value={userId}
                    onChange={(e) => setUserId(e.target.value)}
                    fullWidth
                    required
                  />
                </Grid>

                <Grid item xs={12} md={6}>
                  <TextField
                    label="Expected Return Date"
                    type="date"
                    value={expectedReturnDate}
                    onChange={(e) => setExpectedReturnDate(e.target.value)}
                    fullWidth
                    InputLabelProps={{ shrink: true }}
                  />
                </Grid>

                <Grid item xs={12}>
                  <Button
                    variant="contained"
                    onClick={handleIssue}
                    disabled={loading || asset.status !== 'Available'}
                    fullWidth
                  >
                    {loading ? <CircularProgress size={24} /> : 'Issue Asset'}
                  </Button>
                </Grid>
              </>
            )}
          </Grid>
        )}

        {tab === 1 && (
          <Grid container spacing={3}>
            <Grid item xs={12}>
              <TextField
                label="Transaction ID"
                value={transactionId}
                onChange={(e) => setTransactionId(e.target.value)}
                fullWidth
                required
              />
            </Grid>

            <Grid item xs={12} md={6}>
              <TextField
                select
                label="Condition"
                value={condition}
                onChange={(e) => setCondition(e.target.value)}
                fullWidth
              >
                <MenuItem value="Good">Good</MenuItem>
                <MenuItem value="Fair">Fair</MenuItem>
                <MenuItem value="Poor">Poor</MenuItem>
                <MenuItem value="Damaged">Damaged</MenuItem>
              </TextField>
            </Grid>

            <Grid item xs={12}>
              <Button
                variant="contained"
                onClick={handleReturn}
                disabled={loading}
                fullWidth
              >
                {loading ? <CircularProgress size={24} /> : 'Return Asset'}
              </Button>
            </Grid>
          </Grid>
        )}
      </Paper>
    </Box>
  );
};

export default IssueReturn;

