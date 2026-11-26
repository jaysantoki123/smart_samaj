import React, { useState, useEffect } from 'react';
import api from '../services/api';
import { Megaphone, Plus, Trash2, Calendar, RefreshCw } from 'lucide-react';
import Modal from '../components/Modal';

export default function Notices() {
  const [notices, setNotices] = useState([]);
  const [loading, setLoading] = useState(true);
  const [modalOpen, setModalOpen] = useState(false);
  const [editingNotice, setEditingNotice] = useState(null);
  const [formData, setFormData] = useState({
    title: '',
    content: '',
    is_pinned: 0
  });

  const fetchNotices = async () => {
    try {
      setLoading(true);
      const res = await api.get('/notices');
      if (res.data?.success) {
        // Robust handling whether data is array directly or wrapped in object
        const list = Array.isArray(res.data.data) ? res.data.data : (res.data.data?.notices || []);
        setNotices(list);
      }
    } catch (err) {
      console.error('Failed to load notices:', err);
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    fetchNotices();
  }, []);

  const openCreateModal = () => {
    setEditingNotice(null);
    setFormData({
      title: '',
      content: '',
      is_pinned: 0
    });
    setModalOpen(true);
  };

  const handleSubmit = async (e) => {
    e.preventDefault();
    try {
      if (editingNotice) {
        await api.put(`/admin/notices/${editingNotice.id}`, formData);
      } else {
        await api.post('/admin/notices', formData);
      }
      setModalOpen(false);
      fetchNotices();
    } catch (err) {
      alert(err.response?.data?.message || 'Failed to save notice.');
    }
  };

  const handleDelete = async (id) => {
    if (!window.confirm('Delete this community announcement?')) return;
    try {
      await api.delete(`/admin/notices/${id}`);
      fetchNotices();
    } catch (err) {
      alert(err.response?.data?.message || 'Delete failed.');
    }
  };

  return (
    <div>
      <div className="table-card">
        <div className="table-header">
          <div>
            <h2 className="table-title">Samaj Notices & Circulars</h2>
            <p style={{ color: '#64748b', fontSize: '0.85rem' }}>
              Publish community announcements visible on members' mobile applications
            </p>
          </div>
          <div style={{ display: 'flex', gap: '8px' }}>
            <button onClick={openCreateModal} className="btn btn-primary btn-sm">
              <Plus size={16} />
              Publish Notice
            </button>
            <button onClick={fetchNotices} className="btn btn-secondary btn-sm">
              <RefreshCw size={15} />
            </button>
          </div>
        </div>

        <div style={{ padding: '24px', display: 'grid', gridTemplateColumns: 'repeat(auto-fill, minmax(320px, 1fr))', gap: '20px' }}>
          {notices.length === 0 ? (
            <div style={{ gridColumn: '1 / -1', textAlign: 'center', padding: '40px', color: '#64748b' }}>
              {loading ? 'Loading notices...' : 'No notices published yet.'}
            </div>
          ) : (
            notices.map((n) => (
              <div
                key={n.id}
                style={{
                  border: n.is_pinned ? '1.5px solid #93c5fd' : '1px solid #e2e8f0',
                  borderRadius: '12px',
                  padding: '20px',
                  backgroundColor: n.is_pinned ? '#f8faff' : '#ffffff',
                  boxShadow: 'var(--shadow-sm)',
                  display: 'flex',
                  flexDirection: 'column',
                  justifyContent: 'space-between'
                }}
              >
                <div>
                  <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'flex-start', marginBottom: '8px' }}>
                    <span style={{
                      backgroundColor: n.is_pinned ? '#dbeafe' : '#f1f5f9',
                      color: n.is_pinned ? '#1d4ed8' : '#475569',
                      padding: '3px 8px',
                      borderRadius: '6px',
                      fontSize: '0.72rem',
                      fontWeight: 700,
                      textTransform: 'uppercase'
                    }}>
                      {n.is_pinned ? '📌 Pinned Notice' : 'Circular'}
                    </span>
                    <button
                      onClick={() => handleDelete(n.id)}
                      style={{ border: 'none', background: 'none', color: '#dc2626', cursor: 'pointer', padding: '4px' }}
                      title="Delete"
                    >
                      <Trash2 size={16} />
                    </button>
                  </div>

                  <h3 style={{ fontSize: '1.05rem', fontWeight: 700, color: '#0f172a', marginBottom: '8px' }}>
                    {n.title}
                  </h3>

                  <p style={{ color: '#475569', fontSize: '0.88rem', lineHeight: '1.5' }}>
                    {n.content || n.description}
                  </p>
                </div>

                <div style={{
                  marginTop: '16px',
                  paddingTop: '12px',
                  borderTop: '1px solid #f1f5f9',
                  display: 'flex',
                  alignItems: 'center',
                  gap: '6px',
                  fontSize: '0.78rem',
                  color: '#94a3b8'
                }}>
                  <Calendar size={14} />
                  <span>{n.created_at ? new Date(n.created_at).toLocaleDateString() : 'Active'}</span>
                </div>
              </div>
            ))
          )}
        </div>
      </div>

      {/* Notice Modal */}
      {modalOpen && (
        <Modal
          isOpen={modalOpen}
          onClose={() => setModalOpen(false)}
          title="Publish Samaj Circular"
        >
          <form onSubmit={handleSubmit}>
            <div className="form-group">
              <label className="form-label">Notice Title</label>
              <input
                type="text"
                className="form-input"
                required
                value={formData.title}
                onChange={(e) => setFormData({ ...formData, title: e.target.value })}
                placeholder="e.g. Annual General Body Meeting (સર્વ સામાન્ય સભા)"
              />
            </div>

            <div className="form-group" style={{ display: 'flex', alignItems: 'center', gap: '8px' }}>
              <input
                type="checkbox"
                id="is_pinned"
                checked={!!formData.is_pinned}
                onChange={(e) => setFormData({ ...formData, is_pinned: e.target.checked ? 1 : 0 })}
                style={{ width: '16px', height: '16px' }}
              />
              <label htmlFor="is_pinned" style={{ fontSize: '0.88rem', fontWeight: 600, cursor: 'pointer' }}>
                Pin this notice to top of mobile feed
              </label>
            </div>

            <div className="form-group">
              <label className="form-label">Notice Body / Description</label>
              <textarea
                className="form-textarea"
                rows={5}
                required
                value={formData.content}
                onChange={(e) => setFormData({ ...formData, content: e.target.value })}
                placeholder="Enter complete notice details here..."
              />
            </div>

            <div style={{ display: 'flex', justifyContent: 'flex-end', gap: '10px', marginTop: '20px' }}>
              <button type="button" onClick={() => setModalOpen(false)} className="btn btn-secondary">
                Cancel
              </button>
              <button type="submit" className="btn btn-primary">
                Publish Circular
              </button>
            </div>
          </form>
        </Modal>
      )}
    </div>
  );
}
