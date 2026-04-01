<style scoped>
@import url('https://fonts.googleapis.com/css2?family=Sarabun:wght@300;400;600;800&display=swap');

/* Main Wrapper */
.container {
  font-family: 'Sarabun', sans-serif;
  max-width: 1100px;
}

/* Custom Colors & Utilities */
.text-dark-blue { color: #2c3e50; }
.fw-black { font-weight: 800; }
.bg-primary-soft { background-color: #eef2ff; }
.extra-small { font-size: 0.7rem; }

/* Grid Layout */
.col-md-2-4 { width: 20%; }
@media (max-width: 992px) { .col-md-2-4 { width: 33.33%; } }
@media (max-width: 576px) { .col-md-2-4 { width: 50%; } }

/* Report Cards */
.report-card {
  position: relative;
  padding: 30px 15px;
  border-radius: 24px;
  cursor: pointer;
  text-align: center;
  transition: all 0.4s cubic-bezier(0.175, 0.885, 0.32, 1.275);
  background: #ffffff;
  border: 1px solid rgba(0,0,0,0.05);
}

.report-card:hover {
  transform: translateY(-10px);
  box-shadow: 0 15px 30px rgba(0,0,0,0.1) !important;
}

.report-card.active {
  background: linear-gradient(145deg, #ffffff, #f0f4ff);
  border: 2px solid #3498db;
  box-shadow: 0 10px 20px rgba(52, 152, 219, 0.15);
}

.icon-circle {
  width: 60px;
  height: 60px;
  line-height: 60px;
  margin: 0 auto;
  border-radius: 50%;
  font-size: 1.8rem;
  background: white;
  box-shadow: 0 4px 10px rgba(0,0,0,0.05);
}

.label-text {
  font-weight: 700;
  font-size: 0.85rem;
  color: #64748b;
  margin-top: 10px;
}

.active-indicator {
  position: absolute;
  bottom: 12px;
  left: 50%;
  transform: translateX(-50%);
  width: 25px;
  height: 4px;
  background: #3498db;
  border-radius: 10px;
}

/* Category Colors (Soft Tones) */
.c-top { background: #fffdf2; }
.c-day { background: #f0fff4; }
.c-week { background: #f5f3ff; }
.c-month { background: #effaff; }
.c-year { background: #fff5f5; }

/* Dashboard Cards */
.main-card {
  background: white;
  border-radius: 24px;
  border: none;
}

.filter-card {
  background: #ffffff;
  padding: 15px 20px;
  border-radius: 20px;
  border: 1px solid #e2e8f0;
  box-shadow: 0 4px 6px rgba(0,0,0,0.02);
}

.small-title {
  font-size: 0.75rem;
  font-weight: 800;
  color: #94a3b8;
  text-transform: uppercase;
  margin-bottom: 5px;
  display: block;
}

.custom-date-input {
  border: none;
  font-weight: 600;
  padding: 0;
  color: #3498db;
  cursor: pointer;
}

/* Table Styling */
.table-custom thead th {
  background: #f8fafc;
  border-bottom: none;
  font-size: 0.75rem;
  font-weight: 700;
  color: #64748b;
  padding: 18px 10px;
  text-transform: uppercase;
  letter-spacing: 0.5px;
}

.table-custom tbody tr {
  transition: background 0.3s;
  border-bottom: 1px solid #f1f5f9;
}

.table-custom tbody tr:hover {
  background-color: #fcfdfe;
}

.rank-id {
  width: 28px;
  height: 28px;
  display: inline-flex;
  align-items: center;
  justify-content: center;
  background: #f1f5f9;
  border-radius: 8px;
  font-size: 0.8rem;
  color: #475569;
  font-weight: 700;
}

.badge-qty {
  background: #e0f2fe;
  color: #0369a1;
  font-weight: 700;
  padding: 6px 12px;
  border-radius: 8px;
}

.bill-id {
  font-family: 'Courier New', Courier, monospace;
  background: #f8fafc;
  padding: 4px 8px;
  border-radius: 5px;
  font-weight: bold;
}

/* Chart Decorations */
.title-dot {
  width: 10px;
  height: 10px;
  background: #3498db;
  border-radius: 50%;
  display: inline-block;
}

.chart-legend {
  font-size: 0.8rem;
  color: #64748b;
}

.dot-blue {
  width: 8px;
  height: 8px;
  background: #3498db;
  border-radius: 50%;
  display: inline-block;
}

/* Empty State */
.empty-icon { font-size: 5rem; opacity: 0.3; }
</style>
<template>
  <div class="container mt-5 pb-5 animate__animated animate__fadeIn">
    <div class="d-flex justify-content-between align-items-end mb-5">
      <div>
        <span class="badge bg-primary-soft text-primary px-3 py-2 mb-2">Management Dashboard</span>
        <h2 class="fw-black text-dark-blue mb-0">📊 ระบบรายงานการขาย</h2>
        <p class="text-secondary mt-1">วิเคราะห์ข้อมูลเชิงลึกและสถิติยอดขายแบบเรียลไทม์</p>
      </div>
      <div v-if="loading" class="loading-state">
        <div class="spinner-border text-primary" role="status"></div>
      </div>
    </div>

    <div class="row g-3 mb-5">
      <div v-for="m in menuItems" :key="m.type" class="col-6 col-md-2-4">
        <div
          :class="['report-card', m.class, { active: type === m.type }]"
          @click="changeType(m.type)"
        >
          <div class="icon-circle mb-3">{{ m.icon }}</div>
          <div class="label-text">{{ m.label }}</div>
          <div v-if="type === m.type" class="active-indicator"></div>
        </div>
      </div>
    </div>

    <div v-if="type === 'day'" class="row mb-4 animate__animated animate__slideInRight">
      <div class="col-md-5 col-lg-4 ms-auto">
        <div class="filter-card">
          <div class="d-flex align-items-center">
            <div class="flex-grow-1">
              <label class="small-title">เลือกวันที่ตรวจสอบ</label>
              <input 
                type="date" 
                v-model="date" 
                @change="fetchData" 
                class="form-control custom-date-input"
              >
            </div>
            <div class="ms-3 pt-4">
               <i class="bi bi-calendar-event text-primary fs-4"></i>
            </div>
          </div>
        </div>
      </div>
    </div>

    <div v-if="showChart && rows.length" class="main-card shadow-lg p-4 mb-5 animate__animated animate__zoomIn">
      <div class="d-flex justify-content-between align-items-center mb-4">
        <h5 class="fw-bold m-0 d-flex align-items-center">
          <span class="title-dot me-2"></span>
          กราฟวิเคราะห์{{ currentLabel }}
        </h5>
        <div class="chart-legend">
          <span class="dot-blue"></span> ข้อมูลสรุป
        </div>
      </div>
      <div class="chart-wrapper">
        <canvas ref="chartCanvas"></canvas>
      </div>
    </div>

    <div v-if="rows.length" class="main-card shadow-lg overflow-hidden animate__animated animate__fadeInUp">
      <div class="table-responsive">
        <table class="table table-custom align-middle mb-0">
          <thead>
            <tr>
              <th class="ps-4">#</th>
              <th
                v-for="h in headers"
                :key="h"
                :class="{'text-end pe-4': h.includes('ยอด') || h.includes('จำนวน')}"
              >
                {{ h }}
              </th>
            </tr>
          </thead>
          <tbody>
            <tr v-for="(r, i) in rows" :key="i">
              <td class="ps-4"><span class="rank-id">{{ i + 1 }}</span></td>

              <template v-if="type === 'top_product'">
                <td>
                  <div class="fw-bold text-dark">{{ r.product_name }}</div>
                  <div class="text-muted extra-small">รหัสสินค้า: PID-{{ 100+i }}</div>
                </td>
                <td class="text-end pe-4">
                  <span class="badge badge-qty">{{ r.qty.toLocaleString() }} ชิ้น</span>
                </td>
                <td class="text-end pe-4">
                  <div class="fw-black text-primary">{{ formatPrice(r.total_sales) }}</div>
                </td>
              </template>

              <template v-else-if="type === 'day'">
                <td><span class="bill-id">#{{ r.id }}</span></td>
                <td>{{ formatDate(r.order_date) }}</td>
                <td class="text-end pe-4 fw-black text-success">{{ formatPrice(r.total) }}</td>
              </template>

              <template v-else>
                <td class="fw-bold text-dark">
                  {{ type === 'week' ? 'สัปดาห์ที่ ' + r.week : type === 'month' ? monthName(r.month) : r.year }}
                </td>
                <td class="text-end pe-4 fw-black text-success">{{ formatPrice(r.total) }}</td>
              </template>
            </tr>
          </tbody>
        </table>
      </div>
    </div>

    <div v-else-if="!loading" class="empty-state card border-0 shadow-sm mt-4 text-center py-5 animate__animated animate__pulse">
      <div class="empty-icon mb-3">📂</div>
      <h4 class="fw-bold">ไม่พบข้อมูล</h4>
      <p class="text-muted">ไม่พบรายงาน{{ type === 'day' ? 'ของวันที่ ' + formatDate(date) : 'ในหมวดหมู่นี้' }}</p>
      <button v-if="type === 'day'" class="btn btn-primary rounded-pill px-4" @click="resetToToday">
        กลับไปดูวันนี้
      </button>
    </div>
  </div>
</template> 
<script>
import axios from "axios";
import Chart from "chart.js/auto";

export default {
  data() {
    return {
      type: "month", 
      date: new Date().toISOString().slice(0, 10), // วันปัจจุบันในรูปแบบ YYYY-MM-DD
      year: new Date().getFullYear(),
      rows: [],
      loading: false,
      chart: null,
      renderId: 0,
      menuItems: [
        { type: "top_product", label: "สินค้าขายดี", icon: "🏆", class: "c-top" },
        { type: "day", label: "รายวัน", icon: "📅", class: "c-day" },
        { type: "week", label: "รายสัปดาห์", icon: "📊", class: "c-week" },
        { type: "month", label: "รายเดือน", icon: "🗓️", class: "c-month" },
        { type: "year", label: "รายปี", icon: "📆", class: "c-year" },
      ],
    };
  },
  computed: {
    showChart() {
      return this.rows.length > 0;
    },
    currentLabel() {
      const item = this.menuItems.find(m => m.type === this.type);
      return item ? item.label : "";
    },
    headers() {
      return {
        top_product: ["ชื่อสินค้า", "จำนวนขาย", "ยอดขายรวม"],
        day: ["เลขอ้างอิง", "วันที่สั่งซื้อ", "ยอดชำระ"],
        week: ["ช่วงเวลา", "ยอดขายรวม"],
        month: ["เดือน", "ยอดขายรวม"],
        year: ["ปีคริสต์ศักราช", "ยอดขายรวม"],
      }[this.type] || [];
    },
  },
  mounted() {
    this.fetchData();
  },
  methods: {
    async changeType(t) {
      if (this.type === t) return;
      this.type = t;
      this.rows = [];
      this.destroyChart();
      await this.fetchData();
    },

    async fetchData() {
      this.loading = true;
      const id = ++this.renderId;
      try {
        const res = await axios.get("http://localhost/foodposvue/php_api/report_orders.php", {
          params: { 
            type: this.type, 
            date: this.date, // ส่งค่าวันที่ไปให้ PHP
            year: this.year 
          },
        });
        
        if (id !== this.renderId) return;
        this.rows = Array.isArray(res.data) ? res.data : [];

        if (this.showChart) {
          await this.$nextTick();
          this.renderChart();
        }
      } catch (e) {
        console.error("API Error:", e);
      } finally {
        this.loading = false;
      }
    },

    renderChart() {
      this.destroyChart();
      const canvas = this.$refs.chartCanvas;
      if (!canvas) return;

      const ctx = canvas.getContext("2d");
      
      let labels = [];
      let dataValues = [];
      let chartType = "line";
      let dataLabel = "ยอดขาย (บาท)";

      if (this.type === "top_product") {
        labels = this.rows.map(r => r.product_name);
        dataValues = this.rows.map(r => r.qty);
        chartType = "bar";
        dataLabel = "จำนวนชิ้น";
      } else {
        labels = this.rows.map(r => {
          if (this.type === "week") return "สัปดาห์ " + r.week;
          if (this.type === "month") return this.monthName(r.month);
          if (this.type === "year") return r.year;
          if (this.type === "day") return "บิล #" + r.id;
          return "";
        });
        dataValues = this.rows.map(r => Number(r.total || 0));
        chartType = (this.type === "year" || this.type === "day") ? "bar" : "line";
      }

      this.chart = new Chart(ctx, {
        type: chartType,
        data: {
          labels,
          datasets: [{
            label: dataLabel,
            data: dataValues,
            borderColor: "#3498db",
            backgroundColor: chartType === "bar" ? "#3498dbCC" : "#3498db22",
            fill: true,
            tension: 0.4,
            borderWidth: 2,
            pointRadius: 4
          }]
        },
        options: {
          responsive: true,
          maintainAspectRatio: false,
          plugins: { 
            legend: { display: this.type === 'top_product' } 
          },
          scales: {
            y: { 
              beginAtZero: true,
              ticks: { 
                callback: (v) => this.type === 'top_product' ? v + " ชิ้น" : this.formatPrice(v).replace(".00","") 
              } 
            }
          }
        }
      });
    },

    destroyChart() {
      if (this.chart) {
        this.chart.destroy();
        this.chart = null;
      }
    },

    monthName(m) {
      return ["มกราคม","กุมภาพันธ์","มีนาคม","เมษายน","พฤษภาคม","มิถุนายน","กรกฎาคม","สิงหาคม","กันยายน","ตุลาคม","พฤศจิกายน","ธันวาคม"][m-1] || m;
    },
    formatPrice(v) {
      return new Intl.NumberFormat("th-TH", { style: "currency", currency: "THB" }).format(v);
    },
    formatDate(d) {
      if (!d) return "";
      return new Date(d).toLocaleDateString("th-TH", { day: 'numeric', month: 'short', year: 'numeric' });
    }
  }
};
</script>

<style scoped>
.col-md-2-4 { width: 20%; }
@media (max-width: 992px) { .col-md-2-4 { width: 33.33%; } }
@media (max-width: 576px) { .col-md-2-4 { width: 50%; } }

.report-card {
  padding: 24px 15px;
  border-radius: 16px;
  cursor: pointer;
  text-align: center;
  transition: all 0.3s ease;
  background: #fff;
  border: 2px solid transparent;
  box-shadow: 0 4px 6px rgba(0,0,0,0.02);
}

.report-card:hover {
  transform: translateY(-5px);
  box-shadow: 0 10px 20px rgba(0,0,0,0.08);
}

.report-card.active {
  border-color: #3498db;
  background: #fff !important;
  box-shadow: 0 8px 15px rgba(52, 152, 219, 0.15);
}

.icon-wrapper { font-size: 2rem; }
.label-text { font-weight: 600; font-size: 0.9rem; color: #4a5568; }

.c-top { background: #fff9db; }
.c-day { background: #e6fcf5; }
.c-week { background: #f3f0ff; }
.c-month { background: #e7f5ff; }
.c-year { background: #fff5f5; }

.bg-soft-info { background-color: #e0f7fa; color: #00838f; }
.active-dot {
  width: 8px;
  height: 8px;
  background: #3498db;
  border-radius: 50%;
  margin: 8px auto 0;
}

.chart-container { border-radius: 16px; }
.chart-wrapper { height: 350px; position: relative; }
</style>