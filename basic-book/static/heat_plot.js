// Interactive plot of u(x, t) = exp(-alpha * pi^2 * t) * sin(pi * x).
// The plot is inserted at the position of this script in the page.
(function () {
  var container = document.createElement("div");
  container.innerHTML =
    '<canvas width="600" height="320" style="max-width: 100%; border: 1px solid #ddd"></canvas>' +
    '<div style="margin-top: 0.5em">' +
    '<label>&alpha; = <span class="alpha-value"></span> ' +
    '<input class="alpha" type="range" min="0.1" max="2" step="0.05" value="1"></label>' +
    '&nbsp;&nbsp;' +
    '<label>t = <span class="t-value"></span> ' +
    '<input class="t" type="range" min="0" max="0.5" step="0.005" value="0"></label>' +
    "</div>";
  document.currentScript.parentNode.insertBefore(container, document.currentScript);

  var canvas = container.querySelector("canvas");
  var ctx = canvas.getContext("2d");
  var alphaInput = container.querySelector(".alpha");
  var tInput = container.querySelector(".t");

  var left = 50, right = 570, top = 20, bottom = 280;
  function px(x) { return left + (right - left) * x; }
  function py(u) { return bottom - (bottom - top) * u; }

  function u(alpha, t, x) {
    return Math.exp(-alpha * Math.PI * Math.PI * t) * Math.sin(Math.PI * x);
  }

  function curve(alpha, t, color) {
    ctx.strokeStyle = color;
    ctx.lineWidth = 2;
    ctx.beginPath();
    for (var i = 0; i <= 200; i++) {
      var x = i / 200;
      if (i === 0) ctx.moveTo(px(x), py(u(alpha, t, x)));
      else ctx.lineTo(px(x), py(u(alpha, t, x)));
    }
    ctx.stroke();
  }

  function draw() {
    var alpha = parseFloat(alphaInput.value);
    var t = parseFloat(tInput.value);
    container.querySelector(".alpha-value").textContent = alpha.toFixed(2);
    container.querySelector(".t-value").textContent = t.toFixed(3);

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
    [0, 0.5, 1].forEach(function (v) {
      ctx.fillText(String(v), px(v), bottom + 16);
    });
    ctx.textAlign = "right";
    [0, 0.5, 1].forEach(function (v) {
      ctx.fillText(String(v), left - 6, py(v) + 4);
    });
    ctx.textAlign = "center";
    ctx.fillText("x", (left + right) / 2, bottom + 34);

    // Initial condition (dashed) and the solution at time t
    ctx.setLineDash([5, 5]);
    curve(alpha, 0, "#999");
    ctx.setLineDash([]);
    curve(alpha, t, "#d62728");
  }

  alphaInput.addEventListener("input", draw);
  tInput.addEventListener("input", draw);
  draw();
})();
