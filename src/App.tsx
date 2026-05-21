import { lazy, Suspense } from "react";
import { QueryClient, QueryClientProvider } from "@tanstack/react-query";
import { BrowserRouter, Navigate, Route, Routes } from "react-router-dom";
import { Toaster as Sonner } from "@/components/ui/sonner";
import { Toaster } from "@/components/ui/toaster";
import { TooltipProvider } from "@/components/ui/tooltip";
import Index from "./pages/Index.tsx";
import NotFound from "./pages/NotFound.tsx";
import PreLoader from "./components/PreLoader";
import StaffBrandHeader from "./components/StaffBrandHeader";

// Lazy load staff routes — never loaded for public users
const AdminDashboard = lazy(() => import("./pages/AdminDashboard.tsx"));
const BarberDashboard = lazy(() => import("./pages/BarberDashboard.tsx"));

const queryClient = new QueryClient({
  defaultOptions: {
    queries: {
      refetchOnWindowFocus: false,
      retry: 1,
    },
  },
});

const AdminFallback = () => (
  <div className="min-h-screen bg-background flex flex-col items-center justify-center gap-6 p-4">
    <StaffBrandHeader centered size="lg" />
    <p className="text-white text-sm font-body">Loading...</p>
  </div>
);

const App = () => (
  <QueryClientProvider client={queryClient}>
    <TooltipProvider>
      <PreLoader />
      <Toaster />
      <Sonner />
      <BrowserRouter>
        <Routes>
          <Route path="/" element={<Index />} />
          <Route path="/admin/login" element={<Navigate to="/admin" replace />} />
          <Route path="/admin" element={<Suspense fallback={<AdminFallback />}><AdminDashboard /></Suspense>} />
          <Route path="/barber/login" element={<Navigate to="/barber" replace />} />
          <Route path="/barber" element={<Suspense fallback={<AdminFallback />}><BarberDashboard /></Suspense>} />
          <Route path="*" element={<NotFound />} />
        </Routes>
      </BrowserRouter>
    </TooltipProvider>
  </QueryClientProvider>
);

export default App;
