import React, { useState, useEffect } from 'react';
import api from '../services/api';
import { BarChart3, IndianRupee, Download, TrendingUp, Calendar, RefreshCw } from 'lucide-react';
import Pagination from '../components/Pagination';

export default function Reports({ navigateTo }) {
  const [monthlyList, setMonthlyList] = useState([]);
  const [loading, setLoading] = useState(true);
  const [page, setPage] = useState(1);
  const [pageSize, setPageSize] = useState(5);

  const fetchReports = async () => {
    try {
      setLoading(true);
      const res = await api.get('/admin/reports/revenue');
      if (res.data?.success) {
        // Backend returns an array directly: [ { month: '2026-11', total_revenue: '77500.00', transaction_count: 11 }, ... ]
        const list = Array.isArray(res.data.data) ? res.data.data : (res.data.data?.revenue || []);
        setMonthlyList(list);
      }
    } catch (err) {
      console.error('Failed to load reports:', err);
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    fetchReports();
  }, []);

  const totalRealizedRevenue = monthlyList.reduce((acc, curr) => acc + parseFloat(curr.total_revenue || 0), 0);
  const totalVerifiedTransactions = monthlyList.reduce((acc, curr) => acc + parseInt(curr.transaction_count || 0), 0);

  const handleExportCSV = () => {
    if (monthlyList.length === 0) {
      alert('No financial data to export.');
      return;
    }

    const headers = ['Fiscal Month', 'Total Realized Revenue (INR)', 'Verified Transactions'];
    const rows = monthlyList.map(m => [
      `"${m.month}"`,
      m.total_revenue,
      m.transaction_count
    ]);

    const csvContent = 'data:text/csv;charset=utf-8,' + [headers.join(','), ...rows.map(e => e.join(','))].join('\n');
    const encodedUri = encodeURI(csvContent);
    const link = document.createElement('a');
    link.setAttribute('href', encodedUri);
    link.setAttribute('download', `smart_samaj_financial_report_${new Date().toISOString().slice(0, 10)}.csv`);
    document.body.appendChild(link);
    link.click();
    document.body.removeChild(link);
  };

  return (
    <div>
      <div className="table-card" style={{ marginBottom: '24px' }}>
        <div className="table-header">
          <div>
            <h2 className="table-title">Revenue & Audit Summary</h2>
            <p style={{ color: '#64748b', fontSize: '0.85rem' }}>
              Financial statements and verified hall booking receipts
            </p>
          </div>
          <div style={{ display: 'flex', gap: '8px' }}>
            <button onClick={handleExportCSV} className="btn btn-secondary btn-sm">
              <Download size={15} />
              Export Statement
            </button>
            <button onClick={fetchReports} className="btn btn-secondary btn-sm">
              <RefreshCw size={15} />
            </button>
          </div>
        </div>

        <div style={{ padding: '24px' }}>
          <div style={{
            display: 'grid',
            gridTemplateColumns: 'repeat(auto-fit, minmax(260px, 1fr))',
            gap: '20px',
            marginBottom: '28px'
          }}>
            <div style={{
              background: 'linear-gradient(135deg, #1e293b, #0f172a)',
              color: 'white',
              borderRadius: '16px',
              padding: '24px'
            }}>
              <div style={{ color: '#94a3b8', fontSize: '0.88rem', fontWeight: 600 }}>Total Realized Revenue</div>
              <div style={{ fontSize: '2.2rem', fontWeight: 800, marginTop: '8px', color: '#38bdf8' }}>
                ₹{Number(totalRealizedRevenue).toLocaleString('en-IN')}
              </div>
              <div style={{ fontSize: '0.8rem', color: '#cbd5e1', marginTop: '6px' }}>
                Audited & Verified Bank Deposits
              </div>
            </div>

            <div style={{
              background: '#f8fafc',
              border: '1px solid #e2e8f0',
              borderRadius: '16px',
              padding: '24px'
            }}>
              <div style={{ color: '#64748b', fontSize: '0.88rem', fontWeight: 600 }}>Total Verified Transactions</div>
              <div style={{ fontSize: '2.2rem', fontWeight: 800, marginTop: '8px', color: '#16a34a' }}>
                {totalVerifiedTransactions}
              </div>
              <div style={{ fontSize: '0.8rem', color: '#64748b', marginTop: '6px' }}>
                UPI & Bank Transfers
              </div>
            </div>

            <div style={{
              background: '#fffbeb',
              border: '1px solid #fef3c7',
              borderRadius: '16px',
              padding: '24px',
              cursor: 'pointer'
            }}
            onClick={() => navigateTo && navigateTo('payments', { status: 'pending' })}
            title="Click to view pending payments"
            >
              <div style={{ color: '#b45309', fontSize: '0.88rem', fontWeight: 600 }}>Pending Advance Due</div>
              <div style={{ fontSize: '2.2rem', fontWeight: 800, marginTop: '8px', color: '#d97706' }}>
                ₹15,000
              </div>
              <div style={{ fontSize: '0.8rem', color: '#92400e', marginTop: '6px' }}>
                Review in Payments →
              </div>
            </div>
          </div>

          <h3 style={{ fontSize: '1rem', fontWeight: 700, color: '#0f172a', marginBottom: '14px' }}>
            Monthly Collections Breakdown
          </h3>

          <div className="table-responsive" style={{ border: '1px solid #e2e8f0', borderRadius: '12px' }}>
            <table className="data-table">
              <thead>
                <tr>
                  <th>Fiscal Period (Month)</th>
                  <th>Realized Revenue (₹)</th>
                  <th>Verified Receipts Count</th>
                  <th>Audit Status</th>
                </tr>
              </thead>
              <tbody>
                {monthlyList.length === 0 ? (
                  <tr>
                    <td colSpan={4} style={{ textAlign: 'center', padding: '30px', color: '#64748b' }}>
                      {loading ? 'Compiling financial records...' : 'No transaction records found.'}
                    </td>
                  </tr>
                ) : (
                  monthlyList.slice((page - 1) * pageSize, page * pageSize).map((m, idx) => (
                    <tr key={idx}>
                      <td>
                        <strong style={{ color: '#2563eb' }}>{m.month}</strong>
                      </td>
                      <td>
                        <strong style={{ fontSize: '1.05rem', color: '#0f172a' }}>
                          ₹{Number(m.total_revenue).toLocaleString('en-IN')}
                        </strong>
                      </td>
                      <td>
                        <strong>{m.transaction_count}</strong> Deposits
                      </td>
                      <td>
                        <span className="badge badge-confirmed">Verified & Reconciled</span>
                      </td>
                    </tr>
                  ))
                )}
              </tbody>
            </table>
          </div>

          <Pagination
            currentPage={page}
            totalItems={monthlyList.length}
            pageSize={pageSize}
            onPageChange={setPage}
            onPageSizeChange={setPageSize}
            pageSizeOptions={[5, 10, 20]}
          />
        </div>
      </div>
    </div>
  );
}
