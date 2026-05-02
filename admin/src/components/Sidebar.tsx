import { LayoutDashboard, BookOpen, Mic2, Users, Trophy, Settings, LogOut, Target } from "lucide-react";
import { cn } from "../lib/utils";

const NAV_ITEMS = [
  { id: "dashboard", label: "Dashboard", icon: LayoutDashboard },
  { id: "content", label: "Learning Path", icon: BookOpen },
  { id: "placement", label: "Placement Tests", icon: Target },
  { id: "practice", label: "Practice Hub", icon: Mic2 },
  { id: "users", label: "Utilisateurs", icon: Users },
  { id: "leagues", label: "Ligues", icon: Trophy },
  { id: "settings", label: "Paramètres", icon: Settings },
];

interface SidebarProps {
  currentTab: string;
  onTabChange: (tab: string) => void;
  user: any;
}

export function Sidebar({ currentTab, onTabChange, user }: SidebarProps) {
  return (
    <aside className="w-64 sidebar-gradient text-white flex flex-col p-6 h-screen sticky top-0 z-10">
      <div className="flex items-center gap-3 mb-10">
        <div className="w-10 h-10 bg-[#84FB42] rounded-xl flex items-center justify-center font-bold text-[#2E7300] text-xl">
          L
        </div>
        <span className="text-2xl font-black tracking-tight">
          LingoVibe
        </span>
      </div>

      <nav className="flex-1 space-y-2">
        {NAV_ITEMS.map((item) => {
          const Icon = item.icon;
          const isActive = currentTab === item.id;
          return (
            <button
              key={item.id}
              onClick={() => onTabChange(item.id)}
              className={cn(
                "w-full flex items-center gap-3 px-4 py-3 transition-all cursor-pointer text-sm",
                isActive
                  ? "bg-[#84FB42]/20 rounded-2xl border border-[#84FB42]/30 text-white font-semibold"
                  : "opacity-60 hover:opacity-100 text-white font-medium"
              )}
            >
              <Icon
                size={20}
                className={cn(
                  "transition-colors",
                  isActive ? "text-[#84FB42]" : ""
                )}
              />
              {item.label}
            </button>
          );
        })}
      </nav>

      <div className="mt-auto pt-6 border-t border-white/10">
        <div className="flex items-center gap-3 px-4 py-2 bg-white/10 rounded-xl">
          <div className="w-8 h-8 rounded-full bg-brand-secondary flex items-center justify-center text-xs text-white font-bold">
            {user ? user.full_name?.charAt(0) : "?"}
          </div>
          <div className="flex flex-col text-left text-white">
            <span className="text-xs font-bold">{user ? user.full_name : "Chargement..."}</span>
            <span className="text-[10px] opacity-60">Admin LingoVibe</span>
          </div>
        </div>
      </div>
    </aside>
  );
}
