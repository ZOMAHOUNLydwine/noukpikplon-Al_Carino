import { useState, useEffect } from "react";
import { Sidebar } from "./Sidebar";
import Dashboard from "../pages/Dashboard";
import ContentManagement from "../pages/ContentManagement";
import PlacementTests from "../pages/PlacementTests";
import PracticeHub from "../pages/PracticeHub";
import UsersGamification from "../pages/UsersGamification";
import LeagueManagement from "../pages/LeagueManagement";
import Settings from "../pages/Settings";
import Login from "../pages/Login";
import { AnimatePresence, motion } from "motion/react";

import api from "../lib/api";

export function Layout() {
  const [currentTab, setCurrentTab] = useState("dashboard");
  const [isAuthenticated, setIsAuthenticated] = useState(!!localStorage.getItem("admin_token"));
  const [user, setUser] = useState<any>(null);

  useEffect(() => {
    if (isAuthenticated) {
      api.get("/users/me")
        .then(res => setUser(res.data))
        .catch(() => {
          localStorage.removeItem("admin_token");
          setIsAuthenticated(false);
        });
    }
  }, [isAuthenticated]);

  if (!isAuthenticated) {
    return <Login onLogin={() => setIsAuthenticated(true)} />;
  }

  return (
    <div className="flex min-h-screen bg-brand-bg overflow-hidden relative">
      <div className="absolute top-[-10%] left-[-10%] w-[40%] h-[40%] rounded-full bg-brand-container/20 blur-[120px] pointer-events-none" />
      <div className="absolute bottom-[-10%] right-[-10%] w-[40%] h-[40%] rounded-full bg-brand-secondary/10 blur-[120px] pointer-events-none" />
      
      <Sidebar currentTab={currentTab} onTabChange={setCurrentTab} user={user} />
      
      <main className="flex-1 max-h-screen overflow-y-auto w-full relative">
        <div className="max-w-7xl mx-auto p-8 relative min-h-full">
          <AnimatePresence mode="wait">
            <motion.div
              key={currentTab}
              initial={{ opacity: 0, y: 10 }}
              animate={{ opacity: 1, y: 0 }}
              exit={{ opacity: 0, y: -10 }}
              transition={{ duration: 0.2 }}
              className="h-full"
            >
              {currentTab === "dashboard" && <Dashboard />}
              {currentTab === "content" && <ContentManagement />}
              {currentTab === "placement" && <PlacementTests />}
              {currentTab === "practice" && <PracticeHub />}
              {currentTab === "users" && <UsersGamification />}
              {currentTab === "leagues" && <LeagueManagement />}
              {currentTab === "settings" && <Settings />}
            </motion.div>
          </AnimatePresence>
        </div>
      </main>
    </div>
  );
}
