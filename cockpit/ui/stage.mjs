// cockpit/ui/stage.mjs
// Live Stage host: idle = DroidConstellation (constellation.mjs), projected = renderStageFigure (figures.mjs).
// Crossfades between the two, keeps breadcrumbs/attribution in sync, and degrades to an honest card
// if a figure module fails to load. Owned by ui-craft; figure internals owned by ui-figures.

import { esc, attrKey, taskStatus, cleanStep, stagesHtml } from "/tasks.mjs";

let figuresMod = null;
let constMod = null;
const ready = Promise.allSettled([
  import("/figures.mjs").then((m) => (figuresMod = m)),
  import("/constellation.mjs").then((m) => (constMod = m))
]);

export class LiveStage {
  constructor(o) {
    Object.assign(this, o); // stageEl, canvas, figureHost, tooltip, crumbHome, crumbSep, crumbTask, attrEl, wireEl, actionBtn, onNodeClick, onSelectTask, onRunInspect, onError
    this.state = null;
    this.activeTask = null;
    this.figure = null;
    this.figureKind = "";
    this.inspectorOut = "";
    this.constellation = null;
    this.ready = ready.then(() => this._init());
    this.crumbHome.addEventListener("click", () => this.onHome?.());
  }

  _init() {
    if (constMod) {
      try {
        const C = constMod.DroidConstellation || constMod.Constellation;
        this.constellation = new C(this.canvas, {
          tooltip: this.tooltip,
          onSelectNode: (id, node) => this.onNodeClick?.(node || { id }),
          onSelectTask: (taskId) => this.onSelectTask?.(taskId)
        });
        if (this.state) this.constellation.setState(this.state);
        if (!this.activeTask) this.constellation.start();
      } catch (err) {
        this.onError?.("constellation", err);
        this._drawCanvasFallback(err);
      }
    } else {
      this._drawCanvasFallback(new Error("constellation.mjs failed to load"));
    }
    if (this.activeTask) this.projectTask(this.activeTask, true);
  }

  _drawCanvasFallback(err) {
    const ctx = this.canvas.getContext("2d");
    const r = this.canvas.parentElement.getBoundingClientRect();
    const dpr = Math.min(window.devicePixelRatio || 1, 2);
    this.canvas.width = r.width * dpr;
    this.canvas.height = r.height * dpr;
    ctx.setTransform(dpr, 0, 0, dpr, 0, 0);
    ctx.fillStyle = "#6b645c";
    ctx.font = "12px ui-monospace, SF Mono, monospace";
    ctx.textAlign = "center";
    ctx.fillText(`constellation unavailable: ${err?.message || err}`, r.width / 2, r.height / 2);
  }

  setState(state) {
    this.state = state;
    this.constellation?.setState(state);
    if (this.activeTask) {
      const t = (state.tasks || []).find((x) => x.id === this.activeTask.id);
      if (t) {
        this.activeTask = t;
        this._syncChrome(t);
        if (this.figure?.update) {
          try { this.figure.update(t, state); } catch (_) { /* keep last good frame */ }
        } else if (!figuresMod) {
          this._renderFallback(t);
        }
      }
    }
  }

  pulse(kind, target) {
    try { this.constellation?.pulse?.(kind, target); } catch (_) {}
  }

  resize() {
    this.constellation?.resize?.();
  }

  setInspectorOutput(out) {
    this.inspectorOut = out || "";
    if (this.activeTask?.figure === "diff") this.projectTask(this.activeTask, true);
  }

  showOverview() {
    this.activeTask = null;
    this.stageEl.classList.remove("is-projecting");
    this.crumbHome.classList.add("is-current");
    this.crumbSep.classList.add("hidden");
    this.crumbTask.classList.add("hidden");
    this.attrEl.classList.add("hidden");
    this.wireEl.classList.add("hidden");
    this.actionBtn.classList.add("hidden");
    this.constellation?.start?.();
    this.constellation?.setSelectedNode?.(null);
    // tear the figure down after the crossfade so it doesn't vanish mid-fade
    const fig = this.figure;
    this.figure = null;
    this.figureKind = "";
    setTimeout(() => {
      if (!this.activeTask) {
        try { fig?.destroy?.(); } catch (_) {}
        this.figureHost.innerHTML = "";
      }
    }, 320);
  }

  _syncChrome(t) {
    this.crumbHome.classList.remove("is-current");
    this.crumbSep.classList.remove("hidden");
    this.crumbTask.classList.remove("hidden");
    this.crumbTask.innerHTML = `<span class="tnum">#${t.id}</span>${esc(t.title)}`;
    this.crumbTask.title = t.title;
    this.attrEl.className = `chip chip-${attrKey(t.attribution)}`;
    this.attrEl.textContent = t.attribution;
    this.wireEl.textContent = t.wire || "";
    this.wireEl.title = t.wire || "";
    this.wireEl.classList.toggle("hidden", !t.wire);
  }

  projectTask(task, force = false) {
    const same = this.activeTask?.id === task.id && !force;
    this.activeTask = task;
    this._syncChrome(task);
    this.stageEl.classList.add("is-projecting");
    this.tooltip.classList.add("hidden");
    this.tooltip.classList.remove("is-visible");
    this.constellation?.stop?.();

    if (task.figure === "diff") {
      this.actionBtn.textContent = "Re-run omega-inspector";
      this.actionBtn.onclick = () => this.onRunInspect?.();
      this.actionBtn.classList.remove("hidden");
    } else {
      this.actionBtn.classList.add("hidden");
    }
    if (same && this.figure) return;

    try { this.figure?.destroy?.(); } catch (_) {}
    this.figure = null;
    this.figureHost.innerHTML = "";
    // re-trigger the enter transition for task-to-task swaps
    this.figureHost.style.transition = "none";
    this.figureHost.style.opacity = "0";
    this.figureHost.style.transform = "translateY(10px) scale(0.985)";
    void this.figureHost.offsetWidth;
    this.figureHost.style.transition = "";
    this.figureHost.style.opacity = "";
    this.figureHost.style.transform = "";

    if (figuresMod?.renderStageFigure) {
      try {
        this.figure = figuresMod.renderStageFigure(this.figureHost, task, this.state, {
          inspectorOutput: this.inspectorOut,
          onRunInspect: () => this.onRunInspect?.()
        });
        this.figureKind = task.figure;
        return;
      } catch (err) {
        this.onError?.("figures", err);
      }
    }
    this._renderFallback(task);
  }

  // Honest summary card: shows only fields the hub actually returned.
  _renderFallback(t) {
    const st = taskStatus(t);
    this.figureHost.innerHTML = `
      <div class="fallback-card">
        <div class="fallback-row"><span class="chip chip-${attrKey(t.attribution)}">${esc(t.attribution)}</span><span class="chip chip-muted">${esc(t.safety)}</span><span class="chip chip-muted">${esc(st.label)}</span></div>
        <h3>${esc(t.title)}</h3>
        <p>${esc(t.reply || cleanStep(t))}</p>
        ${stagesHtml(t.stage, { lg: true })}
        <div class="fallback-empty">figure renderer unavailable · showing hub receipt only</div>
      </div>`;
  }
}
