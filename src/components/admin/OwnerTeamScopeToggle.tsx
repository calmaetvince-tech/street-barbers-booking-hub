import { Button } from "@/components/ui/button";

export type BookingScope = "owner" | "team" | "all";

type Props = {
  scope: BookingScope;
  onScopeChange: (scope: BookingScope) => void;
  ownerName: string;
  ownerCount: number;
  teamCount: number;
};

const OwnerTeamScopeToggle = ({
  scope,
  onScopeChange,
  ownerName,
  ownerCount,
  teamCount,
}: Props) => (
  <div className="flex flex-wrap gap-1 bg-muted/30 p-1 rounded-md w-fit">
    <Button
      size="sm"
      variant={scope === "owner" ? "default" : "ghost"}
      onClick={() => onScopeChange("owner")}
      className="h-8 px-3 text-xs"
    >
      {ownerName} ({ownerCount})
    </Button>
    <Button
      size="sm"
      variant={scope === "team" ? "default" : "ghost"}
      onClick={() => onScopeChange("team")}
      className="h-8 px-3 text-xs"
    >
      Team ({teamCount})
    </Button>
    <Button
      size="sm"
      variant={scope === "all" ? "default" : "ghost"}
      onClick={() => onScopeChange("all")}
      className="h-8 px-3 text-xs"
    >
      All ({ownerCount + teamCount})
    </Button>
  </div>
);

export default OwnerTeamScopeToggle;
