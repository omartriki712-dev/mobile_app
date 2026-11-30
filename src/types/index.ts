export type UserRole = 'employer' | 'employee';

export interface UserAccount {
  id: number;
  username: string;
  email: string;
  password: string;
  firstname: string;
  lastname: string;
  role: UserRole;
  companyName: string;
  phone: string;
}

export interface Supplier {
  id: number;
  name: string;
}

export interface Category {
  id: number;
  name: string;
}

export interface Department {
  id: number;
  name: string;
}

export interface Employee {
  id: number;
  firstName: string;
  lastName: string;
  email: string;
  phoneNumber: string;
  department: Department | null;
  hasAccess: boolean;
  receiptCount: number;
  userId?: number;
}

export interface Receipt {
  id: number;
  controlledInvoiceNumber: string;
  traderSystemInvoiceNumber: string;
  dateInvoice: string; // YYYY-MM-DD
  supplier: Supplier;
  totalAmount: number;
  vatRate: number;
  vat: number;
  netAmount: number;
  currency: string;
  category: Category;
  paymentMethod: string;
  mPesaReference?: string;
  notes?: string;
  employee?: {
    id: number;
    firstName: string;
    lastName: string;
    email: string;
    username: string;
  };
}

export interface InvoicePrefillData {
  controlledInvoiceNumber?: string;
  traderSystemInvoiceNumber?: string;
  dateInvoice?: string;
  supplier?: string;
  category?: string;
  totalAmount?: number;
  vatRate?: number;
  netAmount?: number;
  vat?: number;
  currency?: string;
  paymentMethod?: string;
  mPesaReference?: string;
  notes?: string;
}

export interface VatReportItem {
  id: number;
  supplierName: string;
  categoryName: string;
  dateInvoice: string;
  controlledInvoiceNumber: string;
  netAmount: number;
  vatRate: number;
  vat: number;
  totalAmount: number;
  currency: string;
  employeeName?: string;
}

export interface LeaderboardEntry {
  rank: number;
  userId: number;
  username: string;
  fullName: string;
  role: UserRole;
  receiptCount: number;
  totalVat: number;
  totalNet: number;
  totalAmount: number;
}

export interface PrivacyPolicySection {
  title: string;
  paragraphs: string[];
}

export interface ToastMessage {
  id: string;
  message: string;
  type: 'success' | 'error' | 'info';
}

export type AppRoute =
  | '/onboarding'
  | '/onboarding/security'
  | '/auth/login'
  | '/auth/signup/step1'
  | '/auth/signup/step2'
  | '/auth/reset-password'
  | '/auth/otp-verify'
  | '/auth/change-password'
  | '/privacy-policy'
  | '/expenses'
  | '/invoices'
  | '/form'
  | '/scan'
  | '/statistics'
  | '/vat'
  | '/suppliers'
  | '/categories'
  | '/leaderboard'
  | '/employees'
  | '/employees/create'
  | '/employees/edit'
  | '/departments'
  | '/departments/create'
  | '/departments/edit'
  | '/profile';
