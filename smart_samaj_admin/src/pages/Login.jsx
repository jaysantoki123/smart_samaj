import React, { useState } from 'react';
import { useAuth } from '../context/AuthContext';
import { ShieldCheck, Phone, KeyRound, ArrowRight, CheckCircle2 } from 'lucide-react';

export default function Login() {
  const { sendOtp, verifyOtp } = useAuth();
  const [mobileNumber, setMobileNumber] = useState('9999999999');
  const [otpCode, setOtpCode] = useState('123456');
  const [step, setStep] = useState(1); // 1: mobile, 2: otp
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState('');
  const [infoMessage, setInfoMessage] = useState('');

  const handleSendOtp = async (e) => {
    e.preventDefault();
    if (!mobileNumber || mobileNumber.length < 10) {
      setError('Please enter a valid 10-digit mobile number.');
      return;
    }
    setError('');
    setLoading(true);
    try {
      const res = await sendOtp(mobileNumber);
      setStep(2);
      setInfoMessage(res?.data?.mock_otp ? `Demo OTP: ${res.data.mock_otp}` : 'OTP sent successfully!');
    } catch (err) {
      setError(err.response?.data?.message || err.message || 'Failed to send OTP.');
    } finally {
      setLoading(false);
    }
  };

  const handleVerifyOtp = async (e) => {
    e.preventDefault();
    if (!otpCode || otpCode.length < 4) {
      setError('Please enter the 6-digit OTP code.');
      return;
    }
    setError('');
    setLoading(true);
    try {
      await verifyOtp(mobileNumber, otpCode);
    } catch (err) {
      setError(err.response?.data?.message || err.message || 'Verification failed.');
    } finally {
      setLoading(false);
    }
  };

  // Instant one-click login for test convenience (authenticates via API dynamically)
  const handleQuickDemoLogin = async () => {
    setError('');
    setLoading(true);
    try {
      await verifyOtp('9999999999', '123456');
    } catch (err) {
      setError(err.response?.data?.message || err.message || 'Verification failed.');
    } finally {
      setLoading(false);
    }
  };

  return (
    <div className="login-container">
      <div className="login-card">
        <div style={{ textAlign: 'center', marginBottom: '28px' }}>
          <div style={{
            width: '56px',
            height: '56px',
            borderRadius: '16px',
            background: 'linear-gradient(135deg, #2563eb, #1d4ed8)',
            display: 'inline-flex',
            alignItems: 'center',
            justifyContent: 'center',
            color: 'white',
            marginBottom: '16px',
            boxShadow: '0 8px 16px rgba(37, 99, 235, 0.3)'
          }}>
            <ShieldCheck size={32} />
          </div>
          <h2 style={{ fontSize: '1.5rem', fontWeight: 800, color: '#0f172a', letterSpacing: '-0.02em' }}>
            Smart Samaj Admin
          </h2>
          <p style={{ color: '#64748b', fontSize: '0.88rem', marginTop: '6px' }}>
            Secure Portal for Samaj Trustees & Hall Management
          </p>
        </div>

        {error && (
          <div style={{
            padding: '12px 14px',
            backgroundColor: '#fef2f2',
            border: '1px solid #fee2e2',
            borderRadius: '8px',
            color: '#b91c1c',
            fontSize: '0.85rem',
            marginBottom: '20px'
          }}>
            {error}
          </div>
        )}

        {infoMessage && (
          <div style={{
            padding: '12px 14px',
            backgroundColor: '#eff6ff',
            border: '1px solid #dbeafe',
            borderRadius: '8px',
            color: '#1d4ed8',
            fontSize: '0.85rem',
            marginBottom: '20px',
            display: 'flex',
            alignItems: 'center',
            gap: '8px'
          }}>
            <CheckCircle2 size={18} />
            <span>{infoMessage}</span>
          </div>
        )}

        {step === 1 ? (
          <form onSubmit={handleSendOtp}>
            <div className="form-group">
              <label className="form-label">Admin Registered Mobile Number</label>
              <div style={{ position: 'relative' }}>
                <input
                  type="tel"
                  className="form-input"
                  style={{ paddingLeft: '40px' }}
                  placeholder="e.g. 9999999999"
                  value={mobileNumber}
                  onChange={(e) => setMobileNumber(e.target.value)}
                  maxLength={15}
                  required
                />
                <Phone size={18} style={{ position: 'absolute', left: '13px', top: '13px', color: '#94a3b8' }} />
              </div>
              <small style={{ color: '#64748b', fontSize: '0.78rem', marginTop: '4px', display: 'block' }}>
                Default seeded admin: <strong>9999999999</strong>
              </small>
            </div>

            <button
              type="submit"
              className="btn btn-primary"
              style={{ width: '100%', padding: '12px' }}
              disabled={loading}
            >
              {loading ? 'Sending OTP...' : 'Send Login OTP'}
              <ArrowRight size={18} />
            </button>
          </form>
        ) : (
          <form onSubmit={handleVerifyOtp}>
            <div className="form-group">
              <label className="form-label">Enter 6-Digit Verification Code</label>
              <div style={{ position: 'relative' }}>
                <input
                  type="text"
                  className="form-input"
                  style={{ paddingLeft: '40px', letterSpacing: '4px', fontSize: '1.1rem', fontWeight: 700 }}
                  placeholder="123456"
                  value={otpCode}
                  onChange={(e) => setOtpCode(e.target.value)}
                  maxLength={6}
                  required
                />
                <KeyRound size={18} style={{ position: 'absolute', left: '13px', top: '13px', color: '#94a3b8' }} />
              </div>
            </div>

            <button
              type="submit"
              className="btn btn-primary"
              style={{ width: '100%', padding: '12px' }}
              disabled={loading}
            >
              {loading ? 'Verifying...' : 'Verify & Access Dashboard'}
            </button>

            <button
              type="button"
              onClick={() => setStep(1)}
              style={{
                background: 'none',
                border: 'none',
                color: '#64748b',
                width: '100%',
                marginTop: '14px',
                cursor: 'pointer',
                fontSize: '0.85rem'
              }}
            >
              Change Mobile Number
            </button>
          </form>
        )}

        <div style={{
          marginTop: '28px',
          paddingTop: '20px',
          borderTop: '1px solid #f1f5f9',
          textAlign: 'center'
        }}>
          <button
            type="button"
            onClick={handleQuickDemoLogin}
            style={{
              background: '#f8fafc',
              border: '1px dashed #cbd5e1',
              padding: '10px 16px',
              borderRadius: '8px',
              fontSize: '0.82rem',
              color: '#334155',
              fontWeight: 600,
              cursor: 'pointer',
              width: '100%',
              display: 'flex',
              alignItems: 'center',
              justifyContent: 'center',
              gap: '6px'
            }}
          >
            <span>⚡ Instant One-Click Admin Sign-In (Demo)</span>
          </button>
        </div>
      </div>
    </div>
  );
}
