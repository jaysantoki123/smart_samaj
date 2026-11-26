import React, { useState, useEffect } from 'react';
import api from '../services/api';
import { Building2, Plus, Edit2, Trash2, CheckCircle2, XCircle, RefreshCw } from 'lucide-react';
import Modal from '../components/Modal';
import Pagination from '../components/Pagination';

export default function HallSections({ navigateTo }) {
  const [sections, setSections] = useState([]);
  const [loading, setLoading] = useState(true);
  const [modalOpen, setModalOpen] = useState(false);
  const [editingSection, setEditingSection] = useState(null);
  const [page, setPage] = useState(1);
  const [pageSize, setPageSize] = useState(5);
  const [formData, setFormData] = useState({
    name: '',
    capacity: 200,
    price_per_day: 5000,
    has_ac: true,
    description: '',
    hall_id: 1
  });

  const fetchSections = async () => {
    try {
      setLoading(true);
      const res = await api.get('/admin/hall-sections');
      if (res.data?.success) {
        // Robust handling whether data is array directly or wrapped in object
        const list = Array.isArray(res.data.data) ? res.data.data : (res.data.data?.sections || []);
        setSections(list);
      }
    } catch (err) {
      console.error('Failed to load hall sections:', err);
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    fetchSections();
  }, []);

  const openCreateModal = () => {
    setEditingSection(null);
    setFormData({
      name: '',
      capacity: 200,
      price_per_day: 5000,
      has_ac: true,
      description: '',
      hall_id: 1
    });
    setModalOpen(true);
  };

  const openEditModal = (s) => {
    setEditingSection(s);
    setFormData({
      name: s.name,
      capacity: s.capacity,
      price_per_day: parseFloat(s.price_per_day) || 0,
      has_ac: !!s.has_ac,
      description: s.description || '',
      hall_id: s.hall_id || 1
    });
    setModalOpen(true);
  };

  const handleSubmit = async (e) => {
    e.preventDefault();
    try {
      if (editingSection) {
        await api.put(`/admin/hall-sections/${editingSection.id}`, formData);
      } else {
        await api.post('/admin/hall-sections', formData);
      }
      setModalOpen(false);
      fetchSections();
    } catch (err) {
      alert(err.response?.data?.message || 'Operation failed.');
    }
  };

  const handleDelete = async (id) => {
    if (!window.confirm('Are you sure you want to delete this hall section?')) return;
    try {
      await api.delete(`/admin/hall-sections/${id}`);
      fetchSections();
    } catch (err) {
      alert(err.response?.data?.message || 'Delete failed.');
    }
  };

  return (
    <div>
      <div className="table-card">
        <div className="table-header">
          <div>
            <h2 className="table-title">Hall Facilities & Section Tariffs</h2>
            <p style={{ color: '#64748b', fontSize: '0.85rem' }}>
              Manage community halls, conference rooms, AC amenities, and daily tariffs
            </p>
          </div>
          <div style={{ display: 'flex', gap: '8px' }}>
            <button onClick={openCreateModal} className="btn btn-primary btn-sm">
              <Plus size={16} />
              Add New Section
            </button>
            <button onClick={fetchSections} className="btn btn-secondary btn-sm">
              <RefreshCw size={15} />
            </button>
          </div>
        </div>

        <div className="table-responsive">
          <table className="data-table">
            <thead>
              <tr>
                <th>Section Name</th>
                <th>Capacity</th>
                <th>Air Conditioning</th>
                <th>Daily Rate (₹)</th>
                <th>Description</th>
                <th>Actions</th>
              </tr>
            </thead>
            <tbody>
              {sections.length === 0 ? (
                <tr>
                  <td colSpan={6} style={{ textAlign: 'center', padding: '48px', color: '#64748b' }}>
                    {loading ? 'Loading hall sections...' : 'No sections found.'}
                  </td>
                </tr>
              ) : (
                sections.slice((page - 1) * pageSize, page * pageSize).map((s) => (
                  <tr key={s.id}>
                    <td>
                      <div style={{ fontWeight: 700, color: '#0f172a' }}>{s.name}</div>
                      <div style={{ fontSize: '0.78rem', color: '#64748b' }}>Facility ID: #{s.id}</div>
                    </td>
                    <td>
                      <strong>{s.capacity}</strong> Persons
                    </td>
                    <td>
                      {s.has_ac ? (
                        <span style={{ color: '#16a34a', display: 'flex', alignItems: 'center', gap: '4px', fontWeight: 600 }}>
                          <CheckCircle2 size={16} /> AC Equipped
                        </span>
                      ) : (
                        <span style={{ color: '#64748b', display: 'flex', alignItems: 'center', gap: '4px' }}>
                          <XCircle size={16} /> Non-AC
                        </span>
                      )}
                    </td>
                    <td>
                      <strong style={{ color: '#2563eb', fontSize: '1rem' }}>
                        ₹{Number(s.price_per_day).toLocaleString('en-IN')}
                      </strong>
                    </td>
                    <td style={{ maxWidth: '280px', color: '#64748b', fontSize: '0.85rem' }}>
                      {s.description || 'Standard community hall facility'}
                    </td>
                    <td>
                      <div style={{ display: 'flex', gap: '8px' }}>
                        <button
                          onClick={() => openEditModal(s)}
                          className="btn btn-secondary btn-sm"
                          title="Edit"
                        >
                          <Edit2 size={14} />
                        </button>
                        <button
                          onClick={() => handleDelete(s.id)}
                          className="btn btn-danger btn-sm"
                          title="Delete"
                        >
                          <Trash2 size={14} />
                        </button>
                      </div>
                    </td>
                  </tr>
                ))
              )}
            </tbody>
          </table>
        </div>

        <Pagination
          currentPage={page}
          totalItems={sections.length}
          pageSize={pageSize}
          onPageChange={setPage}
          onPageSizeChange={setPageSize}
          pageSizeOptions={[5, 10, 20]}
        />
      </div>

      {/* Add / Edit Section Modal */}
      {modalOpen && (
        <Modal
          isOpen={modalOpen}
          onClose={() => setModalOpen(false)}
          title={editingSection ? 'Edit Hall Section' : 'Add New Hall Section'}
        >
          <form onSubmit={handleSubmit}>
            <div className="form-group">
              <label className="form-label">Section Name</label>
              <input
                type="text"
                className="form-input"
                required
                value={formData.name}
                onChange={(e) => setFormData({ ...formData, name: e.target.value })}
                placeholder="e.g. Main AC Auditorium"
              />
            </div>

            <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: '16px' }}>
              <div className="form-group">
                <label className="form-label">Capacity (Guests)</label>
                <input
                  type="number"
                  className="form-input"
                  required
                  min={1}
                  value={formData.capacity}
                  onChange={(e) => setFormData({ ...formData, capacity: parseInt(e.target.value) || 0 })}
                />
              </div>

              <div className="form-group">
                <label className="form-label">Daily Tariff (₹)</label>
                <input
                  type="number"
                  className="form-input"
                  required
                  min={0}
                  value={formData.price_per_day}
                  onChange={(e) => setFormData({ ...formData, price_per_day: parseFloat(e.target.value) || 0 })}
                />
              </div>
            </div>

            <div className="form-group" style={{ display: 'flex', alignItems: 'center', gap: '10px' }}>
              <input
                type="checkbox"
                id="has_ac"
                checked={formData.has_ac}
                onChange={(e) => setFormData({ ...formData, has_ac: e.target.checked })}
                style={{ width: '18px', height: '18px', cursor: 'pointer' }}
              />
              <label htmlFor="has_ac" style={{ cursor: 'pointer', fontSize: '0.9rem', fontWeight: 600 }}>
                Equipped with Air Conditioning (AC)
              </label>
            </div>

            <div className="form-group">
              <label className="form-label">Description / Amenities</label>
              <textarea
                className="form-textarea"
                rows={3}
                value={formData.description}
                onChange={(e) => setFormData({ ...formData, description: e.target.value })}
                placeholder="Provide details about seating, stage, sound system, dining setup..."
              />
            </div>

            <div style={{ display: 'flex', justifyContent: 'flex-end', gap: '10px', marginTop: '20px' }}>
              <button type="button" onClick={() => setModalOpen(false)} className="btn btn-secondary">
                Cancel
              </button>
              <button type="submit" className="btn btn-primary">
                {editingSection ? 'Save Changes' : 'Create Section'}
              </button>
            </div>
          </form>
        </Modal>
      )}
    </div>
  );
}
