# A worked chapter {#ch:example}

This chapter shows every convention the book's Markdown provides, on one small
piece of mathematics: the box filter of a periodic function. Replace it with
the first real chapter.

## The problem

A pattern sampled more coarsely than it varies aliases.[]{.index entry="aliasing"}
The remedy is to return the average of the pattern over the area a sample
covers, its *footprint*[]{.index entry="footprint"}, instead of its value at a
point.

::: {.definition #def:box title="Box-filtered function"}
Let $f\colon\R\to\R$ be integrable and $w>0$. The box filter of $f$ with
width $w$ is
$$
\bar f_w(x) = \frac{1}{w}\int_{x-w/2}^{x+w/2} f(t)\dd t
            = \frac{F(x+w/2)-F(x-w/2)}{w},
\label{eq:box}
$$
where $F$ is any antiderivative of $f$.
:::

::: {.theorem #thm:period}
If $f$ has period $1$ and mean $\mu$, then $\bar f_w \to \mu$ uniformly as
$w\to\infty$.
:::

::: proof
Write $w = n + r$ with $n=\floor{w}$ and $0\le r<1$. The integral over $n$
whole periods is $n\mu$, and the rest differs from $r\mu$ by at most
$2r\norm{f}_\infty$, so $\abs{\bar f_w(x)-\mu}\le 2\norm{f}_\infty/w$.
:::

::: keyidea
Filtering a procedural function is integrating it. When the antiderivative has
a closed form, as in [](#eq:box), the filter costs two evaluations and no
samples.
:::

## In code

[](#lst:pulse){.Cref} is [](#eq:box) for a pulse train of duty cycle $d$, whose
antiderivative is $d\floor{t}+\min(\fract t, d)$.

```{.wgsl #lst:pulse caption="A box-filtered pulse train."}
fn pulse_integral(t: f32, d: f32) -> f32 {
  return d * floor(t) + min(fract(t), d);
}
fn filtered_pulse_train(x: f32, w: f32, d: f32) -> f32 {
  return (pulse_integral(x + 0.5 * w, d) - pulse_integral(x - 0.5 * w, d)) / w;
}
```

The same function in the repository is `wgsl/math/shape.wgsl`{.coderef}.

::: {.notebook href="https://example.org/notebooks/filtering"}
Move the footprint and watch the pulse train turn grey without aliasing.
:::

::: example
For $d=\tfrac12$ and $w=1$, [](#eq:box) gives $\bar f_1\equiv\tfrac12$ for
every $x$: a footprint of exactly one period sees only the mean, as
[](#thm:period) predicts in the limit.
:::

::: remark
The quantities in this book carry units where they have them, such as
$\SI{16.7}{\milli\second}$ for one frame at $\SI{60}{\hertz}$.
:::

Citations use the shared bibliography [@lamport1994latex].

## Exercises {-}

::: exercise
Show that $\bar f_w$ in [](#eq:box) is continuous in $x$ even when $f$ is not.
:::

::: solution
$F$ is continuous because $f$ is integrable, and $\bar f_w$ is a difference of
two translates of $F$ divided by $w$.
:::

::: exercise
For the pulse train of [](#lst:pulse), find the widths $w$ for which
$\bar f_w$ is constant.
:::

::: solution
For $0<d<1$, exactly the positive integers: a footprint of $n$ whole periods
sees $n d$ whatever its position, and any other width sees a part of a period
whose share of the pulse depends on $x$.
:::
