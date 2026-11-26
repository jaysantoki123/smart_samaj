import React, { useState, useEffect } from 'react';
import api from '../services/api';
import { Settings as SettingsIcon, Save, CheckCircle2 } from 'lucide-react';

export default function Settings() {
  const [settings, setSettings] = useState({
    samaj_name: 'Shree Kadva Patidar Samaj Trust',
    contact_phone: '+91 99999 99999',
    office_address: 'Samaj Bhavan, Ring Road, Rajkot, Gujarat',
    advance_payment_percentage: 50,
    upi_id: 'smart.samaj@upi',
    cancellation_rules: 'Full refund if cancelled 15 days before the event. 50% refund between 7 to 14 days.'
  });
  const [loading, setLoading] = useState(false);
  const [saved, setSaved] = useState(false);

  useEffect(() => {
    const loadSettings = async () => {
      try {
        const res = await api.get('/admin/settings');
        if (res.data?.success) {
          const cfg = res.data.settings || res.data.data?.settings;
          if (cfg) {
            setSettings(prev => ({ ...prev, ...cfg }));
          }
        }
      } catch (err) {
        // Fallback to defaults
      }
    };
    loadSettings();
  }, []);

  const handleSave = async (e) => {
    e.preventDefault();
    setLoading(true);
    setSaved(false);
    try {
      await api.put('/admin/settings', settings);
      setSaved(true);
      setTimeout(() => setSaved(false), 3000);
    } catch (err) {
      alert(err.response?.data?.message || 'Failed to update settings.');
    } finally {
      setLoading(false);
    }
  };

  return (
    <div style={{ maxWidth: '800px' }}>
      <div className="table-card">
        <div className="table-header">
          <div>
            <h2 className="table-title">Trust & Booking Configuration</h2>
            <p style={{ color: '#64748b', fontSize: '0.85rem' }}>
              Manage Samaj office contact information, UPI payment gateway handles, and rules
            </p>
          </div>
        </div>

        <form onSubmit={handleSave} style={{ padding: '24px' }}>
          {saved && (
            <div style={{
              padding: '12px 16px',
              backgroundColor: '#f0fdf4',
              border: '1px solid #bbf7d0',
              borderRadius: '8px',
              color: '#15803d',
              fontSize: '0.88rem',
              marginBottom: '20px',
              display: 'flex',
              alignItems: 'center',
              gap: '8px'
            }}>
              <CheckCircle2 size={18} />
              <span>Settings updated successfully!</span>
            </div>
          )}

          <div className="form-group">
            <label className="form-label">Samaj Trust Official Name</label>
            <input
              type="text"
              className="form-input"
              value={settings.samaj_name}
              onChange={(e) => setSettings({ ...settings, samaj_name: e.target.value })}
              required
            />
          </div>

          <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: '16px' }}>
            <div className="form-group">
              <label className="form-label">Support Helpline / Phone</label>
              <input
                type="text"
                className="form-input"
                value={settings.contact_phone}
                onChange={(e) => setSettings({ ...settings, contact_phone: e.target.value })}
                required
              />
            </div>

            <div className="form-group">
              <label className="form-label">Samaj Trust UPI ID</label>
              <input
                type="text"
                className="form-input"
                value={settings.upi_id}
                onChange={(e) => setSettings({ ...settings, upi_id: e.target.value })}
                required
              />
            </div>
          </div>

          <div className="form-group">
            <label className="form-label">Office & Hall Physical Address</label>
            <input
              type="text"
              className="form-input"
              value={settings.office_address}
              onChange={(e) => setSettings({ ...settings, office_address: e.target.value })}
              required
            />
          </div>

          <div className="form-group">
            <label className="form-label">Cancellation & Refund Policy</label>
            <textarea
              className="form-textarea"
              rows={3}
              value={settings.cancellation_rules}
              onChange={(e) => setSettings({ ...settings, cancellation_rules: e.target.value })}
            />
          </div>

          <div style={{ display: 'flex', justifyContent: 'flex-end', marginTop: '24px' }}>
            <button type="submit" disabled={loading} className="btn btn-primary">
              <Save size={16} />
              {loading ? 'Saving Changes...' : 'Save Configuration'}
            </button>
          </div>
        </form>
      </div>
    </div>
  );
}
