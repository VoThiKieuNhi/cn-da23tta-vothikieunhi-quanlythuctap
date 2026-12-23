import { lazy, Suspense } from 'react'
import { BrowserRouter, Navigate, Route, Routes } from 'react-router-dom'
import { SkeletonCard, SkeletonStats } from './components/ui'
import Landing from './pages/landing/Landing'
import Login from './pages/auth/Login'
import ProtectedRoute from './components/ProtectedRoute'
import AdminLayout from './layouts/AdminLayout'
import StudentLayout from './layouts/StudentLayout'
import LecturerLayout from './layouts/LecturerLayout'
import MentorLayout from './layouts/MentorLayout'
const LecturerDashboard = lazy(() => import('./pages/lecturer/LecturerDashboard'))
const MentorDashboard = lazy(() => import('./pages/mentor/MentorDashboard'))
const AdminReports = lazy(() => import('./pages/admin/AdminReports'))
const LecturerStudents = lazy(() => import('./pages/lecturer/LecturerStudents'))
const LecturerReports = lazy(() => import('./pages/lecturer/LecturerReports'))
const LecturerEvaluations = lazy(() => import('./pages/lecturer/LecturerEvaluations'))
const LecturerStudentProgress = lazy(() => import('./pages/lecturer/LecturerStudentProgress'))
const StudentProfile = lazy(() => import('./pages/student/StudentProfile'))
const StudentDashboard = lazy(() => import('./pages/student/StudentDashboard'))
const StudentInternshipRegistration = lazy(() => import('./pages/student/StudentInternshipRegistration'))
const StudentProgress = lazy(() => import('./pages/student/StudentProgress'))
const StudentReports = lazy(() => import('./pages/student/StudentReports'))
const StudentEvaluation = lazy(() => import('./pages/student/StudentEvaluation'))
const MentorStudents = lazy(() => import('./pages/mentor/MentorStudents'))
const MentorEvaluation = lazy(() => import('./pages/mentor/MentorEvaluation'))
const MentorProgress = lazy(() => import('./pages/mentor/MentorProgress'))
const AdminDashboard = lazy(() => import('./pages/admin/AdminDashboard'))
const AdminStudents = lazy(() => import('./pages/admin/AdminStudents'))
const AdminLecturers = lazy(() => import('./pages/admin/AdminLecturers'))
const AdminCompanies = lazy(() => import('./pages/admin/AdminCompanies'))
const AdminInternshipPeriods = lazy(() => import('./pages/admin/AdminInternshipPeriods'))
const AdminRegistrations = lazy(() => import('./pages/admin/AdminRegistrations'))
const AdminAssignments = lazy(() => import('./pages/admin/AdminAssignments'))
const AdminDocuments = lazy(() => import('./pages/admin/AdminDocuments'))
const AdminEvaluations = lazy(() => import('./pages/admin/AdminEvaluations'))
const AdminPasswordResetRequests = lazy(() => import('./pages/admin/AdminPasswordResetRequests'))
const StudentDocuments = lazy(() => import('./pages/student/StudentDocuments'))

function PageLoading() { return <div role="status"><SkeletonStats /><SkeletonCard lines={4} /></div> }

export default function App() {
  return (
    <BrowserRouter>
      <Routes>
        <Route path="/" element={<Landing />} />
        <Route path="/login" element={<Login key="main-login" />} />
        <Route path="/admin/login" element={<Login key="admin-login" admin />} />
        <Route path="/admin" element={<ProtectedRoute role="ADMIN"><AdminLayout /></ProtectedRoute>}>
          <Route index element={<Navigate to="dashboard" replace />} />
          <Route path="dashboard" element={<Suspense fallback={<PageLoading />}><AdminDashboard /></Suspense>} />
          <Route path="students" element={<Suspense fallback={<PageLoading />}><AdminStudents /></Suspense>} />
          <Route path="lecturers" element={<Suspense fallback={<PageLoading />}><AdminLecturers /></Suspense>} />
          <Route path="companies" element={<Suspense fallback={<PageLoading />}><AdminCompanies /></Suspense>} />
          <Route path="internship-periods" element={<Suspense fallback={<PageLoading />}><AdminInternshipPeriods /></Suspense>} />
          <Route path="registrations" element={<Suspense fallback={<PageLoading />}><AdminRegistrations /></Suspense>} />
          <Route path="assignments" element={<Suspense fallback={<PageLoading />}><AdminAssignments /></Suspense>} />
          <Route path="reports" element={<Suspense fallback={<PageLoading />}><AdminReports /></Suspense>} />
          <Route path="documents" element={<Suspense fallback={<PageLoading />}><AdminDocuments /></Suspense>} />
          <Route path="evaluations" element={<Suspense fallback={<PageLoading />}><AdminEvaluations /></Suspense>} />
          <Route path="password-reset-requests" element={<Suspense fallback={<PageLoading />}><AdminPasswordResetRequests /></Suspense>} />
        </Route>
        <Route path="/student" element={<ProtectedRoute role="SINH_VIEN"><StudentLayout /></ProtectedRoute>}>
          <Route index element={<Navigate to="dashboard" replace />} />
          <Route path="dashboard" element={<Suspense fallback={<PageLoading />}><StudentDashboard /></Suspense>} />
          <Route path="internship-registration" element={<Suspense fallback={<PageLoading />}><StudentInternshipRegistration /></Suspense>} />
          <Route path="progress" element={<Suspense fallback={<PageLoading />}><StudentProgress /></Suspense>} />
          <Route path="reports" element={<Suspense fallback={<PageLoading />}><StudentReports /></Suspense>} />
          <Route path="profile" element={<Suspense fallback={<PageLoading />}><StudentProfile /></Suspense>} />
          <Route path="evaluation" element={<Suspense fallback={<PageLoading />}><StudentEvaluation /></Suspense>} />
          <Route path="documents" element={<Suspense fallback={<PageLoading />}><StudentDocuments /></Suspense>} />
        </Route>
        <Route path="/lecturer" element={<ProtectedRoute role="GIANG_VIEN"><LecturerLayout /></ProtectedRoute>}>
          <Route index element={<Navigate to="dashboard" replace />} />
          <Route path="dashboard" element={<Suspense fallback={<PageLoading />}><LecturerDashboard /></Suspense>} />
          <Route path="students" element={<Suspense fallback={<PageLoading />}><LecturerStudents /></Suspense>} />
          <Route path="reports" element={<Suspense fallback={<PageLoading />}><LecturerReports /></Suspense>} />
          <Route path="evaluations" element={<Suspense fallback={<PageLoading />}><LecturerEvaluations /></Suspense>} />
          <Route path="students/:registrationId/progress" element={<Suspense fallback={<PageLoading />}><LecturerStudentProgress /></Suspense>} />
        </Route>
        <Route path="/mentor" element={<ProtectedRoute role="MENTOR"><MentorLayout /></ProtectedRoute>}>
          <Route index element={<Navigate to="dashboard" replace />} />
          <Route path="dashboard" element={<Suspense fallback={<PageLoading />}><MentorDashboard /></Suspense>} />
          <Route path="students" element={<Suspense fallback={<PageLoading />}><MentorStudents /></Suspense>} />
          <Route path="students/:registrationId/progress" element={<Suspense fallback={<PageLoading />}><MentorProgress /></Suspense>} />
          <Route path="students/:registrationId/evaluation" element={<Suspense fallback={<PageLoading />}><MentorEvaluation /></Suspense>} />
        </Route>
        <Route path="*" element={<Navigate to="/login" replace />} />
      </Routes>
    </BrowserRouter>
  )
}
