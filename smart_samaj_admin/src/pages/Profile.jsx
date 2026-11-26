import React, { useState, useEffect } from 'react';
import api from '../services/api';
import { useAuth } from '../context/AuthContext';
import {
  User,
  ShieldCheck,
  Phone,
  Calendar,
  Languages,
  CheckCircle2,
  AlertCircle,
  Save,
  Lock,
  Key,
  Shield,
  FileCheck,
  Users,
  Bell,
  Building2,
  Receipt
} from 'lucide-react';

export default function Profile() {
  const { user, updateUserData } = useAuth();

  const [name, setName] = useState(user?.name || '');
  const [language, setLanguage] = useState(user?.preferred_language || 'gu');
  const [profileImage, setProfileImage] = useState(user?.profile_image || '');
  const [loading, setLoading] = useState(false);
  const [initialLoading, setInitialLoading] = useState(true);
  const [feedback, setFeedback] = useState(null); // { type: 'success' | 'error', message: '' }

  // Load fresh profile from API
  useEffect(() => {
    const fetchProfile = async () => {
      try {
        setInitialLoading(true);
        const res = await api.get('/users/profile');
        if (res.data?.success && res.data?.data) {
          const d = res.data.data;
          setName(d.name || '');
          setLanguage(d.preferred_language || 'gu');
          setProfileImage(d.profile_image || '');
          updateUserData(d);
        }
      } catch (err) {
        console.error('Error fetching admin profile:', err);
      } finally {
        setInitialLoading(false);
      }
    };

    fetchProfile();
  }, []);

  const handleSubmit = async (e) => {
    e.preventDefault();
    if (!name.trim()) {
      setFeedback({ type: 'error', message: 'Full name cannot be blank.' });
      return;
    }

    try {
      setLoading(true);
      setFeedback(null);

      const res = await api.put('/users/profile', {
        name: name.trim(),
        preferred_language: language
      });

      if (res.data?.success) {
        setFeedback({
          type: 'success',
          message: 'Profile details successfully updated!'
        });
        updateUserData(res.data.data);
      } else {
        setFeedback({
          type: 'error',
          message: res.data?.message || 'Failed to update profile.'
        });
      }
    } catch (err) {
      console.error('Error updating profile:', err);
      setFeedback({
        type: 'error',
        message: err.response?.data?.message || 'Network error updating profile.'
      });
    } finally {
      setLoading(false);
    }
  };

  const getLanguageLabel = (code) => {
    switch (code) {
      case 'gu': return 'Gujarati (ગુજરાતી)';
      case 'hi': return 'Hindi (हिन्दी)';
      case 'en': return 'English';
      default: return code;
    }
  };

  return (
    <div style={{ maxWidth: '1080px', margin: '0 auto' }}>
      {/* Top Banner Card */}
      <div style={{
        background: 'linear-gradient(135deg, #1e293b 0%, #0f172a 100%)',
        borderRadius: '12px',
        padding: '32px',
        color: 'white',
        marginBottom: '24px',
        display: 'flex',
        alignItems: 'center',
        justifyContent: 'space-between',
        flexWrap: 'wrap',
        gap: '20px',
        boxShadow: '0 10px 25px -5px rgba(0, 0, 0, 0.2)'
      }}>
        <div style={{ display: 'flex', alignItems: 'center', gap: '20px' }}>
          <div style={{
            width: '80px',
            height: '80px',
            borderRadius: '50%',
            background: '#2563eb',
            color: '#ffffff',
            display: 'flex',
            alignItems: 'center',
            justifyContent: 'center',
            fontSize: '2rem',
            fontWeight: 700,
            boxShadow: '0 4px 14px rgba(37, 99, 235, 0.4)',
            border: '3px solid rgba(255, 255, 255, 0.15)'
          }}>
            {name ? name.charAt(0).toUpperCase() : 'A'}
          </div>

          <div>
            <div style={{ display: 'flex', alignItems: 'center', gap: '10px', marginBottom: '6px' }}>
              <h2 style={{ fontSize: '1.45rem', fontWeight: 700, margin: 0 }}>
                {name || 'Administrator'}
              </h2>
              <span style={{
                background: 'rgba(37, 99, 235, 0.25)',
                color: '#60a5fa',
                border: '1px solid rgba(96, 165, 250, 0.4)',
                padding: '2px 10px',
                borderRadius: '9999px',
                fontSize: '0.78rem',
                fontWeight: 600,
                display: 'inline-flex',
                alignItems: 'center',
                gap: '4px'
              }}>
                <ShieldCheck size={14} /> Trustee & Admin
              </span>
            </div>

            <div style={{ display: 'flex', gap: '16px', color: '#94a3b8', fontSize: '0.86rem', flexWrap: 'wrap' }}>
              <span style={{ display: 'flex', alignItems: 'center', gap: '6px' }}>
                <Phone size={14} /> +91 {user?.mobile_number || '9999999999'}
              </span>
              <span style={{ display: 'flex', alignItems: 'center', gap: '6px' }}>
                <Languages size={14} /> {getLanguageLabel(language)}
              </span>
              <span style={{ display: 'flex', alignItems: 'center', gap: '6px' }}>
                <Calendar size={14} /> Member ID #{user?.id || 2}
              </span>
            </div>
          </div>
        </div>

        <div style={{
          background: 'rgba(255, 255, 255, 0.06)',
          border: '1px solid rgba(255, 255, 255, 0.1)',
          padding: '12px 20px',
          borderRadius: '8px',
          textAlign: 'right'
        }}>
          <div style={{ fontSize: '0.75rem', color: '#94a3b8', textTransform: 'uppercase', letterSpacing: '0.05em' }}>
            Portal Access Level
          </div>
          <div style={{ fontSize: '1.05rem', fontWeight: 700, color: '#38bdf8' }}>
            Full Administrative Control
          </div>
        </div>
      </div>

      {/* Main Grid: Edit Profile Form + Permissions Overview */}
      <div style={{ display: 'grid', gridTemplateColumns: 'repeat(auto-fit, minmax(360px, 1fr))', gap: '24px' }}>
        
        {/* Left Column: Edit Profile Form */}
        <div className="table-card">
          <div className="table-header">
            <div>
              <h3 className="table-title" style={{ display: 'flex', alignItems: 'center', gap: '8px' }}>
                <User size={18} color="#2563eb" /> Edit Profile Details
              </h3>
              <p style={{ color: '#64748b', fontSize: '0.85rem' }}>
                Update your administrator display name and communication preferences
              </p>
            </div>
          </div>

          <div style={{ padding: '24px' }}>
            {feedback && (
              <div style={{
                padding: '12px 16px',
                borderRadius: '8px',
                marginBottom: '20px',
                display: 'flex',
                alignItems: 'center',
                gap: '8px',
                background: feedback.type === 'success' ? '#dcfce7' : '#fee2e2',
                color: feedback.type === 'success' ? '#166534' : '#991b1b',
                fontSize: '0.88rem',
                fontWeight: 600
              }}>
                {feedback.type === 'success' ? <CheckCircle2 size={18} /> : <AlertCircle size={18} />}
                <span>{feedback.message}</span>
              </div>
            )}

            <form onSubmit={handleSubmit}>
              <div className="form-group" style={{ marginBottom: '18px' }}>
                <label className="form-label" style={{ fontWeight: 600 }}>
                  Administrator Full Name
                </label>
                <input
                  type="text"
                  className="form-input"
                  value={name}
                  onChange={(e) => setName(e.target.value)}
                  placeholder="e.g. Ramesh Patel (Trustee)"
                  required
                />
                <span style={{ fontSize: '0.75rem', color: '#64748b', display: 'block', marginTop: '4px' }}>
                  This name will appear on official hall approvals and Samaj notices.
                </span>
              </div>

              <div className="form-group" style={{ marginBottom: '18px' }}>
                <label className="form-label" style={{ fontWeight: 600 }}>
                  Registered Mobile Number
                </label>
                <div style={{ position: 'relative' }}>
                  <input
                    type="text"
                    className="form-input"
                    value={user?.mobile_number || '9999999999'}
                    disabled
                    style={{ background: '#f1f5f9', color: '#64748b', cursor: 'not-allowed' }}
                  />
                  <span style={{
                    position: 'absolute',
                    right: '12px',
                    top: '50%',
                    transform: 'translateY(-50%)',
                    fontSize: '0.75rem',
                    color: '#94a3b8',
                    display: 'flex',
                    alignItems: 'center',
                    gap: '4px'
                  }}>
                    <Lock size={12} /> Primary Login Key
                  </span>
                </div>
                <span style={{ fontSize: '0.75rem', color: '#64748b', display: 'block', marginTop: '4px' }}>
                  Mobile number is linked to OTP authentication.
                </span>
              </div>

              <div className="form-group" style={{ marginBottom: '24px' }}>
                <label className="form-label" style={{ fontWeight: 600 }}>
                  Preferred Language (ભાષા / भाषा)
                </label>
                <select
                  className="form-input"
                  value={language}
                  onChange={(e) => setLanguage(e.target.value)}
                >
                  <option value="gu">ગુજરાતી (Gujarati) - Primary Samaj Language</option>
                  <option value="hi">हिन्दी (Hindi)</option>
                  <option value="en">English</option>
                </select>
                <span style={{ fontSize: '0.75rem', color: '#64748b', display: 'block', marginTop: '4px' }}>
                  Default language for notifications, receipts, and system alerts.
                </span>
              </div>

              <div style={{ display: 'flex', justifyContent: 'flex-end' }}>
                <button
                  type="submit"
                  className="btn btn-primary"
                  disabled={loading}
                  style={{ minWidth: '150px' }}
                >
                  <Save size={16} />
                  <span>{loading ? 'Saving...' : 'Save Profile Changes'}</span>
                </button>
              </div>
            </form>
          </div>
        </div>

        {/* Right Column: Roles & Granted Privileges */}
        <div style={{ display: 'flex', flexDirection: 'column', gap: '24px' }}>
          
          {/* Security & Access Rights Card */}
          <div className="table-card">
            <div className="table-header">
              <div>
                <h3 className="table-title" style={{ display: 'flex', alignItems: 'center', gap: '8px' }}>
                  <Shield size={18} color="#16a34a" /> Administrator Permissions Matrix
                </h3>
                <p style={{ color: '#64748b', fontSize: '0.85rem' }}>
                  Role privileges assigned to your account
                </p>
              </div>
            </div>

            <div style={{ padding: '20px' }}>
              <div style={{ display: 'flex', flexDirection: 'column', gap: '14px' }}>
                <div style={{ display: 'flex', alignItems: 'flex-start', gap: '12px' }}>
                  <div style={{ background: '#dcfce7', padding: '6px', borderRadius: '6px', color: '#16a34a' }}>
                    <FileCheck size={16} />
                  </div>
                  <div>
                    <strong style={{ fontSize: '0.88rem', color: '#0f172a', display: 'block' }}>
                      Hall Booking Approvals & Rejections
                    </strong>
                    <span style={{ fontSize: '0.8rem', color: '#64748b' }}>
                      Authorized to approve, cancel, or reject hall reservations
                    </span>
                  </div>
                </div>

                <div style={{ display: 'flex', alignItems: 'flex-start', gap: '12px' }}>
                  <div style={{ background: '#dbeafe', padding: '6px', borderRadius: '6px', color: '#2563eb' }}>
                    <Receipt size={16} />
                  </div>
                  <div>
                    <strong style={{ fontSize: '0.88rem', color: '#0f172a', display: 'block' }}>
                      Payment Verifications & Financial Audit
                    </strong>
                    <span style={{ fontSize: '0.8rem', color: '#64748b' }}>
                      Verify bank receipts, audit collections, and export statements
                    </span>
                  </div>
                </div>

                <div style={{ display: 'flex', alignItems: 'flex-start', gap: '12px' }}>
                  <div style={{ background: '#fef3c7', padding: '6px', borderRadius: '6px', color: '#d97706' }}>
                    <Building2 size={16} />
                  </div>
                  <div>
                    <strong style={{ fontSize: '0.88rem', color: '#0f172a', display: 'block' }}>
                      Hall Sections & Tariff Rates
                    </strong>
                    <span style={{ fontSize: '0.8rem', color: '#64748b' }}>
                      Configure community halls, capacity, AC status, and daily fees
                    </span>
                  </div>
                </div>

                <div style={{ display: 'flex', alignItems: 'flex-start', gap: '12px' }}>
                  <div style={{ background: '#f3e8ff', padding: '6px', borderRadius: '6px', color: '#9333ea' }}>
                    <Users size={16} />
                  </div>
                  <div>
                    <strong style={{ fontSize: '0.88rem', color: '#0f172a', display: 'block' }}>
                      User Role Management
                    </strong>
                    <span style={{ fontSize: '0.8rem', color: '#64748b' }}>
                      Promote community members to Trustees/Admins or reassign roles
                    </span>
                  </div>
                </div>

                <div style={{ display: 'flex', alignItems: 'flex-start', gap: '12px' }}>
                  <div style={{ background: '#ffe4e6', padding: '6px', borderRadius: '6px', color: '#e11d48' }}>
                    <Bell size={16} />
                  </div>
                  <div>
                    <strong style={{ fontSize: '0.88rem', color: '#0f172a', display: 'block' }}>
                      Samaj Notices & Circulars
                    </strong>
                    <span style={{ fontSize: '0.8rem', color: '#64748b' }}>
                      Broadcast official community announcements to members' mobile apps
                    </span>
                  </div>
                </div>
              </div>
            </div>
          </div>

          {/* Session Information */}
          <div className="table-card">
            <div style={{ padding: '18px 20px', display: 'flex', alignItems: 'center', justifyContent: 'space-between' }}>
              <div style={{ display: 'flex', alignItems: 'center', gap: '10px' }}>
                <Key size={18} color="#64748b" />
                <div>
                  <div style={{ fontSize: '0.88rem', fontWeight: 600, color: '#0f172a' }}>
                    Secure Admin Session
                  </div>
                  <div style={{ fontSize: '0.78rem', color: '#64748b' }}>
                    Authenticated via HS256 JWT Token
                  </div>
                </div>
              </div>
              <span className="badge badge-verified">
                Active & Synced
              </span>
            </div>
          </div>

        </div>

      </div>
    </div>
  );
}
