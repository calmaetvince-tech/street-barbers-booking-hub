import { useState } from "react";
import { useNavigate } from "react-router-dom";
import { supabase } from "@/integrations/supabase/client";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Card, CardContent, CardHeader } from "@/components/ui/card";
import { toast } from "sonner";
import StaffBrandHeader from "@/components/StaffBrandHeader";

const BarberLogin = () => {
  const [email, setEmail] = useState("");
  const [password, setPassword] = useState("");
  const [loading, setLoading] = useState(false);
  const navigate = useNavigate();

  const handleLogin = async (e: React.FormEvent) => {
    e.preventDefault();
    setLoading(true);

    const { data, error } = await supabase.auth.signInWithPassword({ email, password });

    if (error) {
      toast.error("Invalid credentials");
      setLoading(false);
      return;
    }

    const { data: adminRole } = await supabase
      .from("user_roles")
      .select("role")
      .eq("user_id", data.user.id)
      .eq("role", "admin")
      .maybeSingle();

    if (adminRole) {
      toast.success("Welcome back!");
      navigate("/admin");
      setLoading(false);
      return;
    }

    // Confirm this auth user is linked to a barber record
    const { data: barberRecord } = await supabase
      .from("barbers")
      .select("id")
      .eq("user_id", data.user.id)
      .maybeSingle();

    if (!barberRecord) {
      await supabase.auth.signOut();
      toast.error("No barber account linked to this email.");
      setLoading(false);
      return;
    }

    toast.success("Welcome back!");
    navigate("/barber");
  };

  return (
    <div className="min-h-screen bg-background flex items-center justify-center p-4">
      <Card className="w-full max-w-md">
        <CardHeader className="text-center pb-2">
          <StaffBrandHeader
            centered
            size="lg"
            subtitle="Barber Panel"
            className="mb-2"
          />
          <p className="text-white/80 text-xs font-body">
            Sign in with your name @gmail.com (e.g. kyriakos@gmail.com)
          </p>
        </CardHeader>
        <CardContent>
          <form onSubmit={handleLogin} className="space-y-4">
            <Input
              type="email"
              placeholder="name@gmail.com"
              value={email}
              onChange={(e) => setEmail(e.target.value)}
              required
            />
            <Input
              type="password"
              placeholder="Password"
              value={password}
              onChange={(e) => setPassword(e.target.value)}
              required
            />
            <Button type="submit" className="w-full" disabled={loading}>
              {loading ? "Signing in..." : "Sign In"}
            </Button>
          </form>
        </CardContent>
      </Card>
    </div>
  );
};

export default BarberLogin;
