import React, { useState, useEffect } from 'react';
import api from '../services/api';
import { CreditCard, Check, X, Eye, RefreshCw, Download, FileSpreadsheet } from 'lucide-react';
import Modal from '../components/Modal';
import Pagination from '../components/Pagination';

export default function Payments({ initialFilter = 'all', navigateTo }) {
  const [payments, setPayments] = useState([]);
  const [loading, setLoading] = useState(true);
  const [selectedPayment, setSelectedPayment] = useState(null);
  const [actionLoading, setActionLoading] = useState(false);
  const [filterStatus, setFilterStatus] = useState(initialFilter);
  const [page, setPage] = useState(1);
  const [pageSize, setPageSize] = useState(10);

  useEffect(() => {
    setFilterStatus(initialFilter);
    setPage(1);
  }, [initialFilter]);

  const fetchPayments = async () => {
    try {
      setLoading(true);
      const res = await api.get('/admin/reports/payments');
      if (res.data?.success) {
        // Robust handling whether data is array directly or wrapped in object
        const list = Array.isArray(res.data.data) ? res.data.data : (res.data.data?.payments || []);
        setPayments(list);
      }
    } catch (err) {
      console.error('Failed to load payments:', err);
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    fetchPayments();
  }, []);

  const handleVerify = async (paymentId) => {
    if (!window.confirm('Mark this payment as verified and confirm the reservation?')) return;
    try {
      setActionLoading(true);
      await api.put(`/payments/${paymentId}/verify`);
      setSelectedPayment(null);
      fetchPayments();
    } catch (err) {
      alert(err.response?.data?.message || 'Verification failed.');
    } finally {
      setActionLoading(false);
    }
  };

  const handleReject = async (paymentId) => {
    const reason = prompt('Reason for rejecting transaction receipt:', 'Invalid UTR reference') || '';
    if (!reason) return;
    try {
      setActionLoading(true);
      await api.put(`/payments/${paymentId}/reject`, { reason });
      setSelectedPayment(null);
      fetchPayments();
    } catch (err) {
      alert(err.response?.data?.message || 'Rejection failed.');
    } finally {
      setActionLoading(false);
    }
  };

  const exportPaymentsCSV = () => {
    if (payments.length === 0) {
      alert('No payments to export.');
      return;
    }

    const headers = ['Receipt ID', 'Booking Number', 'Member Name', 'Mobile Number', 'Amount', 'Payment Method', 'UTR Code', 'Status', 'Date'];
    const rows = payments.map(p => [
      `"#${p.id}"`,
      `"${p.booking_number || p.booking?.booking_number || p.booking_id}"`,
      `"${p.user_name || p.user?.name || 'Member'}"`,
      `"${p.mobile_number || p.user?.mobile_number || ''}"`,
      p.amount,
      `"${p.payment_method || 'UPI'}"`,
      `"${p.transaction_id || p.utr_number || 'N/A'}"`,
      `"${p.status}"`,
      `"${p.created_at ? new Date(p.created_at).toLocaleDateString() : ''}"`
    ]);

    const csvContent = 'data:text/csv;charset=utf-8,' + [headers.join(','), ...rows.map(e => e.join(','))].join('\n');
    const encodedUri = encodeURI(csvContent);
    const link = document.createElement('a');
    link.setAttribute('href', encodedUri);
    link.setAttribute('download', `smart_samaj_payments_${new Date().toISOString().slice(0, 10)}.csv`);
    document.body.appendChild(link);
    link.click();
    document.body.removeChild(link);
  };

  const filteredPayments = filterStatus === 'all'
    ? payments
    : payments.filter(p => p.status === filterStatus);

  const paginatedPayments = filteredPayments.slice((page - 1) * pageSize, page * pageSize);

  return (
    <div>
      <div className="table-card">
        {/* Status Filter Tabs */}
        <div className="tabs-container">
          {['all', 'pending', 'verified', 'rejected'].map((st) => (
            <button
              key={st}
              onClick={() => setFilterStatus(st)}
              className={`tab-btn ${filterStatus === st ? 'active' : ''}`}
            >
              {st.charAt(0).toUpperCase() + st.slice(1)}
            </button>
          ))}
        </div>

        <div className="table-header">
          <div>
            <h2 className="table-title">Payments & Transaction Receipts</h2>
            <p style={{ color: '#64748b', fontSize: '0.85rem' }}>
              Verify bank UPI transfers, cash receipts, and advance deposits
            </p>
          </div>

          <div style={{ display: 'flex', gap: '8px' }}>
            <button onClick={exportPaymentsCSV} className="btn btn-secondary btn-sm" title="Download Excel/CSV Report">
              <Download size={15} />
              Export CSV
            </button>
            <button onClick={fetchPayments} className="btn btn-secondary btn-sm">
              <RefreshCw size={15} />
            </button>
          </div>
        </div>

        <div className="table-responsive">
          <table className="data-table">
            <thead>
              <tr>
                <th>Receipt #</th>
                <th>Booking Ref</th>
                <th>Member</th>
                <th>Amount (₹)</th>
                <th>Method</th>
                <th>UTR / Ref Code</th>
                <th>Date</th>
                <th>Status</th>
                <th>Actions</th>
              </tr>
            </thead>
            <tbody>
              {filteredPayments.length === 0 ? (
                <tr>
                  <td colSpan={9} style={{ textAlign: 'center', padding: '48px', color: '#64748b' }}>
                    {loading ? 'Loading payment records...' : `No ${filterStatus !== 'all' ? filterStatus : ''} payment submissions found.`}
                  </td>
                </tr>
              ) : (
                paginatedPayments.map((p) => (
                  <tr key={p.id}>
                    <td>
                      <span style={{ fontWeight: 700, color: '#0f172a' }}>
                        #{p.id}
                      </span>
                    </td>
                    <td>
                      <span style={{ color: '#2563eb', fontWeight: 600 }}>
                        {p.booking_number || p.booking?.booking_number || `#BK-${p.booking_id}`}
                      </span>
                    </td>
                    <td>
                      <div style={{ fontWeight: 600 }}>{p.user_name || p.user?.name || 'Member'}</div>
                      <div style={{ fontSize: '0.78rem', color: '#64748b' }}>{p.mobile_number || p.user?.mobile_number}</div>
                    </td>
                    <td>
                      <strong style={{ color: '#16a34a' }}>₹{Number(p.amount).toLocaleString('en-IN')}</strong>
                    </td>
                    <td>
                      <span style={{ textTransform: 'uppercase', fontSize: '0.82rem', fontWeight: 600 }}>
                        {p.payment_method || 'UPI'}
                      </span>
                    </td>
                    <td>
                      <code style={{ background: '#f1f5f9', padding: '3px 6px', borderRadius: '4px', fontSize: '0.8rem' }}>
                        {p.transaction_id || p.utr_number || 'N/A'}
                      </code>
                    </td>
                    <td>{p.created_at ? new Date(p.created_at).toLocaleDateString() : '-'}</td>
                    <td>
                      <span className={`badge badge-${p.status}`}>
                        {p.status}
                      </span>
                    </td>
                    <td>
                      <div style={{ display: 'flex', gap: '6px' }}>
                        <button
                          onClick={() => setSelectedPayment(p)}
                          className="btn btn-secondary btn-sm"
                          title="View Receipt"
                        >
                          <Eye size={14} />
                        </button>
                        {p.status === 'pending' && (
                          <>
                            <button
                              onClick={() => handleVerify(p.id)}
                              className="btn btn-success btn-sm"
                              title="Verify Payment"
                            >
                              <Check size={14} />
                            </button>
                            <button
                              onClick={() => handleReject(p.id)}
                              className="btn btn-danger btn-sm"
                              title="Reject Receipt"
                            >
                              <X size={14} />
                            </button>
                          </>
                        )}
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
          totalItems={filteredPayments.length}
          pageSize={pageSize}
          onPageChange={setPage}
          onPageSizeChange={setPageSize}
          pageSizeOptions={[5, 10, 20, 50]}
        />
      </div>

      {/* Payment Details Modal */}
      {selectedPayment && (
        <Modal
          isOpen={!!selectedPayment}
          onClose={() => setSelectedPayment(null)}
          title={`Payment Receipt #${selectedPayment.id}`}
          footer={
            <>
              {selectedPayment.status === 'pending' && (
                <>
                  <button
                    disabled={actionLoading}
                    onClick={() => handleReject(selectedPayment.id)}
                    className="btn btn-danger btn-sm"
                  >
                    Reject
                  </button>
                  <button
                    disabled={actionLoading}
                    onClick={() => handleVerify(selectedPayment.id)}
                    className="btn btn-success btn-sm"
                  >
                    Verify & Confirm
                  </button>
                </>
              )}
              <button onClick={() => setSelectedPayment(null)} className="btn btn-secondary btn-sm">
                Close
              </button>
            </>
          }
        >
          <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: '16px', fontSize: '0.9rem' }}>
            <div>
              <div className="stat-label">Member Name</div>
              <div style={{ fontWeight: 600 }}>{selectedPayment.user_name || selectedPayment.user?.name || 'Member'}</div>
            </div>
            <div>
              <div className="stat-label">Payment Amount</div>
              <div style={{ fontSize: '1.25rem', fontWeight: 800, color: '#16a34a' }}>
                ₹{Number(selectedPayment.amount).toLocaleString('en-IN')}
              </div>
            </div>
            <div>
              <div className="stat-label">Payment Method</div>
              <div style={{ fontWeight: 600, textTransform: 'uppercase' }}>
                {selectedPayment.payment_method || 'UPI'}
              </div>
            </div>
            <div>
              <div className="stat-label">UTR / Transaction ID</div>
              <div style={{ fontWeight: 600, fontFamily: 'monospace' }}>
                {selectedPayment.transaction_id || selectedPayment.utr_number || 'N/A'}
              </div>
            </div>
            <div>
              <div className="stat-label">Status</div>
              <span className={`badge badge-${selectedPayment.status}`}>{selectedPayment.status}</span>
            </div>
            <div>
              <div className="stat-label">Payment Date</div>
              <div style={{ fontWeight: 600 }}>
                {selectedPayment.created_at ? new Date(selectedPayment.created_at).toLocaleString() : '-'}
              </div>
            </div>
            {selectedPayment.receipt_url && (
              <div style={{ gridColumn: 'span 2', marginTop: '12px' }}>
                <div className="stat-label">Payment Screenshot</div>
                <img
                  src={`http://localhost:5000/${selectedPayment.receipt_url}`}
                  alt="Receipt"
                  style={{ maxWidth: '100%', maxHeight: '250px', borderRadius: '8px', border: '1px solid #e2e8f0' }}
                />
              </div>
            )}
          </div>
        </Modal>
      )}
    </div>
  );
}
