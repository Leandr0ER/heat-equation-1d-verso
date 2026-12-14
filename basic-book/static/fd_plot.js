// Interactive view of the finite difference solution computed by Lean.
// The data are in the data-json attribute of the element just before this script:
//   dt, x (grid nodes), xFine (fine grid),
//   numerical[n] (FTCS at the nodes), exact[n] (exact solution on the fine grid) and
//   maxError[n], for every time level n.
(function () {
  var script = document.currentScript;
  var data = JSON.parse(script.previousElementSibling.getAttribute("data-json"));
  var steps = data.numerical.length - 1;

  var container = document.createElement("div");
  container.innerHTML =
    '<canvas width="600" height="320" style="max-width: 100%; border: 1px solid #ddd"></canvas>' +
    '<div style="margin-top: 0.5em">' +
    '<label>time step n = <span class="n-value"></span> ' +
    '<input class="n" type="range" min="0" max="' + steps + '" step="1" value="0"></label>' +
    '&nbsp;&nbsp;t = <span class="t-value"></span>' +
    '&nbsp;&nbsp;max error = <span class="err-value"></span>' +
    "</div>";
  script.parentNode.insertBefore(container, script);

  var canvas = container.querySelector("canvas");
  var ctx = canvas.getContext("2d");
  var nInput = container.querySelector(".n");

  var left = 50, right = 570, top = 20, bottom = 280;
  function px(x) { return left + (right - left) * x; }
  function py(u) { return bottom - (bottom - top) * u; }

  function draw() {
    var n = parseInt(nInput.value, 10);
    container.querySelector(".n-value").textContent = n;
    container.querySelector(".t-value").textContent = (n * data.dt).toFixed(3);
    container.querySelector(".err-value").textContent = data.maxError[n].toExponential(2);

    ctx.clearRect(0, 0, canvas.width, canvas.height);

    // Axes, ticks and labels
    ctx.strokeStyle = "#000";
    ctx.lineWidth = 1;
    ctx.beginPath();
    ctx.moveTo(left, top);
    ctx.lineTo(left, bottom);
    ctx.lineTo(right, bottom);
    ctx.stroke();
    ctx.fillStyle = "#000";
    ctx.font = "12px sans-serif";
    ctx.textAlign = "center";
    [0, 0.5, 1].forEach(function (v) { ctx.fillText(String(v), px(v), bottom + 16); });
    ctx.fillText("x", (left + right) / 2, bottom + 34);
    ctx.textAlign = "right";
    [0, 0.5, 1].forEach(function (v) { ctx.fillText(String(v), left - 6, py(v) + 4); });

    // Legend
    ctx.textAlign = "left";
    ctx.strokeStyle = "#1f77b4";
    ctx.lineWidth = 2;
    ctx.beginPath();
    ctx.moveTo(440, 30);
    ctx.lineTo(465, 30);
    ctx.stroke();
    ctx.fillText("exact", 472, 34);
    ctx.fillStyle = "#d62728";
    ctx.beginPath();
    ctx.arc(452, 48, 4, 0, 2 * Math.PI);
    ctx.fill();
    ctx.fillStyle = "#000";
    ctx.fillText("FTCS (Lean)", 472, 52);

    // Exact solution
    ctx.strokeStyle = "#1f77b4";
    ctx.beginPath();
    data.xFine.forEach(function (x, i) {
      if (i === 0) ctx.moveTo(px(x), py(data.exact[n][i]));
      else ctx.lineTo(px(x), py(data.exact[n][i]));
    });
    ctx.stroke();

    // Numerical solution
    ctx.fillStyle = "#d62728";
    data.x.forEach(function (x, i) {
      ctx.beginPath();
      ctx.arc(px(x), py(data.numerical[n][i]), 4, 0, 2 * Math.PI);
      ctx.fill();
    });
  }

  nInput.addEventListener("input", draw);
  draw();
})();
