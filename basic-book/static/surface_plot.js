// Interactive 3D view of the surfaces u(x, t) computed by Lean. Drag to rotate.
// The data are in the data-json attribute of the element just before this script:
//   x, t (the grid) and the surfaces ftcs, exact and error, where surface[j][i] is the
//   value at x[i], t[j].
(function () {
  var script = document.currentScript;
  var data = JSON.parse(script.previousElementSibling.getAttribute("data-json"));

  var container = document.createElement("div");
  container.innerHTML =
    '<canvas width="600" height="420" style="max-width: 100%; border: 1px solid #ddd; cursor: grab"></canvas>' +
    '<div style="margin-top: 0.5em">' +
    '<label><input type="radio" name="surface-field" value="ftcs" checked> FTCS (Lean)</label> ' +
    '<label><input type="radio" name="surface-field" value="exact"> Exact</label> ' +
    '<label><input type="radio" name="surface-field" value="error"> Error |FTCS - exact|</label>' +
    "&nbsp;&nbsp;(drag to rotate)</div>";
  script.parentNode.insertBefore(container, script);

  var canvas = container.querySelector("canvas");
  var ctx = canvas.getContext("2d");
  var field = "ftcs";
  var azimuth = -0.6, elevation = 0.45;

  var stops = [[68, 1, 84], [59, 82, 139], [33, 145, 140], [94, 201, 98], [253, 231, 37]];
  function viridis(v) {
    var s = Math.max(0, Math.min(1, v)) * 4;
    var k = Math.min(3, Math.floor(s));
    var f = s - k;
    var c = stops[k].map(function (a, m) { return Math.round(a + f * (stops[k + 1][m] - a)); });
    return "rgb(" + c.join(",") + ")";
  }

  // Projects a point of the unit cube to the screen, with its depth (larger = closer).
  function project(x, y, z) {
    var X = x - 0.5, Y = y - 0.5, Z = z - 0.5;
    var xr = X * Math.cos(azimuth) - Y * Math.sin(azimuth);
    var yr = X * Math.sin(azimuth) + Y * Math.cos(azimuth);
    var up = Z * Math.cos(elevation) + yr * Math.sin(elevation);
    var depth = Z * Math.sin(elevation) - yr * Math.cos(elevation);
    return [300 + 260 * xr, 185 - 260 * up, depth];
  }

  function draw() {
    var u = data[field];
    var tMax = data.t[data.t.length - 1];
    var uMax = 0;
    u.forEach(function (row) { row.forEach(function (v) { uMax = Math.max(uMax, v); }); });
    function pt(i, j) { return project(data.x[i], data.t[j] / tMax, u[j][i] / uMax); }

    var quads = [];
    for (var j = 0; j + 1 < data.t.length; j++) {
      for (var i = 0; i + 1 < data.x.length; i++) {
        var corners = [pt(i, j), pt(i + 1, j), pt(i + 1, j + 1), pt(i, j + 1)];
        var depth = (corners[0][2] + corners[1][2] + corners[2][2] + corners[3][2]) / 4;
        var avg = (u[j][i] + u[j][i + 1] + u[j + 1][i] + u[j + 1][i + 1]) / 4 / uMax;
        quads.push({ corners: corners, depth: depth, color: viridis(avg) });
      }
    }
    // Painter's algorithm: draw the farthest quads first.
    quads.sort(function (a, b) { return a.depth - b.depth; });

    ctx.clearRect(0, 0, canvas.width, canvas.height);
    // The axes go behind the surface, and their labels on top of it, a little past the ends.
    ctx.lineWidth = 1;
    ctx.strokeStyle = "#000";
    var origin = project(0, 0, 0);
    var axes = [
      [[1, 0, 0], "x (0 to 1)"],
      [[0, 1, 0], "t (0 to " + tMax + ")"],
      [[0, 0, 1], "u (0 to " + uMax.toPrecision(2) + ")"]
    ];
    axes.forEach(function (a) {
      var end = project(a[0][0] * 1.15, a[0][1] * 1.15, a[0][2] * 1.15);
      ctx.beginPath();
      ctx.moveTo(origin[0], origin[1]);
      ctx.lineTo(end[0], end[1]);
      ctx.stroke();
    });

    ctx.strokeStyle = "#333";
    ctx.lineWidth = 0.3;
    quads.forEach(function (q) {
      ctx.fillStyle = q.color;
      ctx.beginPath();
      ctx.moveTo(q.corners[0][0], q.corners[0][1]);
      for (var k = 1; k < 4; k++) ctx.lineTo(q.corners[k][0], q.corners[k][1]);
      ctx.closePath();
      ctx.fill();
      ctx.stroke();
    });

    ctx.font = "13px sans-serif";
    ctx.textAlign = "center";
    ctx.textBaseline = "middle";
    ctx.fillStyle = "#000";
    ctx.strokeStyle = "#fff";
    ctx.lineWidth = 3;
    axes.forEach(function (a) {
      var p = project(a[0][0] * 1.25, a[0][1] * 1.25, a[0][2] * 1.25);
      ctx.strokeText(a[1], p[0], p[1]);
      ctx.fillText(a[1], p[0], p[1]);
    });
  }

  var dragging = null;
  canvas.addEventListener("pointerdown", function (e) {
    dragging = [e.clientX, e.clientY, azimuth, elevation];
    canvas.setPointerCapture(e.pointerId);
  });
  canvas.addEventListener("pointermove", function (e) {
    if (!dragging) return;
    azimuth = dragging[2] + (e.clientX - dragging[0]) * 0.01;
    elevation = Math.max(-1.5, Math.min(1.5, dragging[3] + (e.clientY - dragging[1]) * 0.01));
    draw();
  });
  canvas.addEventListener("pointerup", function () { dragging = null; });
  container.querySelectorAll("input[name=surface-field]").forEach(function (r) {
    r.addEventListener("change", function () { field = r.value; draw(); });
  });
  draw();
})();
