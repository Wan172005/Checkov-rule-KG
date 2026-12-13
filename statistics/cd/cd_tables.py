import numpy as np
import pandas as pd
import matplotlib

matplotlib.use('agg')
import matplotlib.pyplot as plt
from matplotlib.backends.backend_agg import FigureCanvasAgg
import operator
import math

# McNemar test - we'll implement it manually if scipy version doesn't have it
try:
    from statsmodels.stats.contingency_tables import mcnemar as mcnemar_statsmodels
except ImportError:
    mcnemar_statsmodels = None
import networkx
import glob
import os

matplotlib.rcParams['font.family'] = 'serif'
matplotlib.rcParams['font.sans-serif'] = 'Latin Modern Roman'


def load_technique_results(file_pattern='*.csv', column_name='Plan Success'):
    """
    Load results from multiple CSV files, each representing a different technique.

    Args:
        file_pattern: Pattern to match CSV files
        column_name: Name of the column containing binary results

    Returns:
        Dictionary mapping technique names to their binary results
    """
    results = {}

    # Get all CSV files matching the pattern
    csv_files = glob.glob(file_pattern)

    for file_path in csv_files:
        # Extract technique name from filename
        technique_name = os.path.basename(file_path).replace('.csv', '')

        # Load the CSV
        df = pd.read_csv(file_path)

        if column_name in df.columns:
            # Convert boolean strings to actual booleans if needed
            if df[column_name].dtype == 'object':
                df[column_name] = df[column_name].map(
                    {'True': True, 'False': False, 'true': True, 'false': False, 'Success': True, 'Failed': False})

            results[technique_name] = df[column_name].values
        else:
            print(f"Warning: Column '{column_name}' not found in {file_path}")

    return results


def mcnemar_test(y1, y2):
    """
    Perform McNemar's test on two binary arrays.

    Args:
        y1: Binary array for first technique
        y2: Binary array for second technique

    Returns:
        p-value from McNemar's test and contingency table
    """
    # Create contingency table
    # a: both correct, b: y1 correct, y2 wrong
    # c: y1 wrong, y2 correct, d: both wrong
    a = np.sum((y1 == True) & (y2 == True))
    b = np.sum((y1 == True) & (y2 == False))
    c = np.sum((y1 == False) & (y2 == True))
    d = np.sum((y1 == False) & (y2 == False))

    contingency_table = [[a, b], [c, d]]

    # Try to use statsmodels if available
    if mcnemar_statsmodels is not None:
        # Use exact test for small samples, otherwise use correction
        if (b + c) < 25:
            result = mcnemar_statsmodels(contingency_table, exact=True)
        else:
            result = mcnemar_statsmodels(contingency_table, exact=False, correction=True)
        return result.pvalue, contingency_table
    else:
        # Manual implementation of McNemar's test
        n = b + c

        if n == 0:
            # If b + c = 0, the techniques are identical
            return 1.0, contingency_table

        if n < 25:
            # Exact binomial test for small samples
            from scipy.stats import binom
            # Two-tailed test
            p_value = 2 * min(binom.cdf(min(b, c), n, 0.5),
                              1 - binom.cdf(max(b, c) - 1, n, 0.5))
            return min(p_value, 1.0), contingency_table
        else:
            # McNemar's chi-squared test with continuity correction
            from scipy.stats import chi2
            chi_squared = (abs(b - c) - 1) ** 2 / (b + c)
            p_value = 1 - chi2.cdf(chi_squared, df=1)
            return p_value, contingency_table


def calculate_success_rates(results):
    """
    Calculate success rates for each technique.

    Args:
        results: Dictionary mapping technique names to binary results

    Returns:
        Dictionary mapping technique names to success rates
    """
    success_rates = {}
    for technique, values in results.items():
        success_rates[technique] = np.mean(values)
    return success_rates


def mcnemar_holm_correction(results, alpha=0.05):
    """
    Perform pairwise McNemar tests with Holm correction.

    Args:
        results: Dictionary mapping technique names to binary results
        alpha: Significance level

    Returns:
        p_values: List of tuples (technique1, technique2, p_value, is_significant, contingency_table)
        success_rates: Dictionary of success rates for ranking
    """
    techniques = list(results.keys())
    m = len(techniques)
    p_values = []

    # Perform pairwise McNemar tests
    for i in range(m - 1):
        for j in range(i + 1, m):
            technique_1 = techniques[i]
            technique_2 = techniques[j]

            # Get binary results
            y1 = results[technique_1]
            y2 = results[technique_2]

            # Ensure same length
            min_len = min(len(y1), len(y2))
            y1 = y1[:min_len]
            y2 = y2[:min_len]

            # Calculate p-value and get contingency table
            p_value, contingency_table = mcnemar_test(y1, y2)
            p_values.append((technique_1, technique_2, p_value, False, contingency_table))

    # Apply Holm correction
    k = len(p_values)
    p_values.sort(key=operator.itemgetter(2))

    for i in range(k):
        new_alpha = float(alpha / (k - i))
        if p_values[i][2] <= new_alpha:
            p_values[i] = (p_values[i][0], p_values[i][1], p_values[i][2], True, p_values[i][4])
        else:
            break

    # Calculate success rates for ranking
    success_rates = calculate_success_rates(results)

    return p_values, success_rates


def generate_latex_pairwise_table(p_values, success_rates, alpha=0.05, table_type=""):
    """
    Generate a LaTeX table with all pairwise comparisons.

    Args:
        p_values: List of tuples from mcnemar_holm_correction
        success_rates: Dictionary of success rates
        alpha: Significance level
        table_type: String to indicate what type of analysis (e.g., "Technical Validation", "Overall Success")

    Returns:
        String containing LaTeX table code
    """
    techniques = sorted(success_rates.keys())
    n = len(techniques)

    # Create matrix for p-values
    p_matrix = np.ones((n, n))
    sig_matrix = np.zeros((n, n), dtype=bool)

    # Fill the matrix
    for p_val in p_values:
        tech1, tech2, p, is_sig, _ = p_val
        i = techniques.index(tech1)
        j = techniques.index(tech2)
        p_matrix[i][j] = p
        p_matrix[j][i] = p
        sig_matrix[i][j] = is_sig
        sig_matrix[j][i] = is_sig

    latex_code = "\\begin{table}[htbp]\n"
    latex_code += "\\centering\n"
    caption_text = "Pairwise McNemar Test Results (p-values)"
    if table_type:
        caption_text += f" - {table_type}"
    latex_code += f"\\caption{{{caption_text}}}\n"
    latex_code += f"\\label{{tab:pairwise_mcnemar - {table_type}}}\n"
    latex_code += "\\begin{tabular}{l" + "c" * n + "}\n"
    latex_code += "\\toprule\n"

    # Header row
    header = "Technique"
    for tech in techniques:
        tech_escaped = tech.replace('_', '\\_')
        header += f" & {tech_escaped}"
    header += " \\\\\n"
    latex_code += header
    latex_code += "\\midrule\n"

    # Data rows
    for i, tech1 in enumerate(techniques):
        tech1_escaped = tech1.replace('_', '\\_')
        row = tech1_escaped
        for j, tech2 in enumerate(techniques):
            if i == j:
                row += " & --"
            else:
                p_val = p_matrix[i][j]
                if sig_matrix[i][j]:
                    row += f" & \\textbf{{{p_val:.3f}*}}"
                else:
                    row += f" & {p_val:.3f}"
        row += " \\\\\n"
        latex_code += row

    latex_code += "\\bottomrule\n"
    latex_code += "\\end{tabular}\n"
    latex_code += "\\begin{minipage}{\\linewidth}\n"
    latex_code += "    \\centering\n"
    latex_code += f"      \\footnotesize{{\\textit{{Note:}} * indicates significant difference at $\\alpha = {alpha}$ level after Holm correction}}\n"
    latex_code += "    \\end{minipage}\n"
    latex_code += "\\end{table}\n"

    return latex_code


def generate_latex_contingency_tables(p_values, table_type=""):
    """
    Generate LaTeX tables for all contingency tables.

    Args:
        p_values: List of tuples from mcnemar_holm_correction
        table_type: String to indicate what type of analysis

    Returns:
        String containing LaTeX code for all contingency tables
    """
    latex_code = ""

    for i, p_val in enumerate(p_values):
        tech1, tech2, p, is_sig, contingency_table = p_val

        # Extract values from contingency table
        a, b = contingency_table[0]  # both success, tech1 success & tech2 fail
        c, d = contingency_table[1]  # tech1 fail & tech2 success, both fail

        tech1_escaped = tech1.replace('_', '\\_')
        tech2_escaped = tech2.replace('_', '\\_')

        latex_code += "\\begin{table}[htbp]\n"
        latex_code += "\\centering\n"
        caption_text = f"Contingency Table: {tech1_escaped} vs {tech2_escaped}"
        if table_type:
            caption_text += f" - {table_type}"
        latex_code += f"\\caption{{{caption_text}}}\n"
        latex_code += f"\\label{{tab:contingency_{tech1}_{tech2} - {table_type} }}\n"
        latex_code += "\\begin{tabular}{lcc|c}\n"
        latex_code += "\\toprule\n"
        latex_code += f" & \\multicolumn{{2}}{{c}}{{{tech2_escaped}}} & \\\\\n"
        latex_code += f" & Success & Failure & Total \\\\\n"
        latex_code += "\\midrule\n"
        latex_code += f"{tech1_escaped} Success & {a} & {b} & {a + b} \\\\\n"
        latex_code += f"{tech1_escaped} Failure & {c} & {d} & {c + d} \\\\\n"
        latex_code += "\\midrule\n"
        latex_code += f"Total & {a + c} & {b + d} & {a + b + c + d} \\\\\n"
        latex_code += "\\bottomrule\n"
        latex_code += "\\end{tabular}\n"

        # Add p-value and significance as a note
        sig_text = "significant" if is_sig else "not significant"
        latex_code += "\\begin{minipage}{\\linewidth}\n"
        latex_code += "    \\centering\n"
        latex_code += f"      \\footnotesize{{\\textit{{Note:}} McNemar's test: $p = {p:.3f}$ ({sig_text})}}\n"
        latex_code += "    \\end{minipage}\n"
        latex_code += "\\end{table}\n\n"

    return latex_code


def generate_latex_success_rates_table(success_rates):
    """
    Generate a LaTeX table with success rates for each technique.

    Args:
        success_rates: Dictionary of success rates

    Returns:
        String containing LaTeX table code
    """
    # Sort by success rate (descending)
    sorted_rates = sorted(success_rates.items(), key=lambda x: x[1], reverse=True)

    latex_code = "\\begin{table}[htbp]\n"
    latex_code += "\\centering\n"
    latex_code += "\\caption{Success Rates by Technique}\n"
    latex_code += "\\label{tab:success_rates}\n"
    latex_code += "\\begin{tabular}{lc}\n"
    latex_code += "\\toprule\n"
    latex_code += "Technique & Success Rate \\\\\n"
    latex_code += "\\midrule\n"

    for tech, rate in sorted_rates:
        tech_escaped = tech.replace('_', '\\_')
        latex_code += f"{tech_escaped} & {rate:.3f} \\\\\n"

    latex_code += "\\bottomrule\n"
    latex_code += "\\end{tabular}\n"
    latex_code += "\\end{table}\n"

    return latex_code


def graph_ranks(avranks, names, p_values, cd=None, cdmethod=None, lowv=None, highv=None,
                width=6, textspace=1, reverse=False, filename=None, labels=False, **kwargs):
    """
    Draws a CD graph for binary data comparison.
    Modified from the original to work with success rates instead of average ranks.
    """
    width = float(width)
    textspace = float(textspace)

    def nth(l, n):
        """Returns only nth element in a list."""
        n = lloc(l, n)
        return [a[n] for a in l]

    def lloc(l, n):
        """List location in list of list structure."""
        if n < 0:
            return len(l[0]) + n
        else:
            return n

    def print_figure(fig, *args, **kwargs):
        canvas = FigureCanvasAgg(fig)
        canvas.print_figure(*args, **kwargs)

    sums = avranks
    nnames = names
    ssums = sums

    if lowv is None:
        lowv = 0  # For success rates, start from 0
    if highv is None:
        highv = 1  # For success rates, max is 1

    cline = 0.4
    k = len(sums)
    linesblank = 0
    scalewidth = width - 2 * textspace

    def rankpos(rank):
        if not reverse:
            a = rank - lowv
        else:
            a = highv - rank
        return textspace + scalewidth / (highv - lowv) * a

    distanceh = 0.25
    cline += distanceh

    # Calculate height needed for the image
    minnotsignificant = max(2 * 0.2, linesblank)
    height = cline + ((k + 1) / 2) * 0.2 + minnotsignificant

    fig = plt.figure(figsize=(width, height))
    fig.set_facecolor('white')
    ax = fig.add_axes([0, 0, 1, 1])
    ax.set_axis_off()

    hf = 1. / height
    wf = 1. / width

    def hfl(l):
        return [a * hf for a in l]

    def wfl(l):
        return [a * wf for a in l]

    ax.plot([0, 1], [0, 1], c="w")
    ax.set_xlim(0, 1)
    ax.set_ylim(1, 0)

    def line(l, color='k', **kwargs):
        ax.plot(wfl(nth(l, 0)), hfl(nth(l, 1)), color=color, **kwargs)

    def text(x, y, s, *args, **kwargs):
        ax.text(wf * x, hf * y, s, *args, **kwargs)

    line([(textspace, cline), (width - textspace, cline)], linewidth=2)

    bigtick = 0.3
    smalltick = 0.15
    linewidth = 2.0
    linewidth_sign = 4.0

    # Draw ticks for success rate scale (0 to 1)
    tick = None
    for a in np.arange(0, 1.1, 0.1):
        tick = bigtick if abs(a - round(a, 1)) < 0.001 else smalltick
        line([(rankpos(a), cline - tick / 2),
              (rankpos(a), cline)],
             linewidth=2)
        text(rankpos(a), cline - tick / 2 - 0.05, f"{a:.1f}",
             ha="center", va="bottom", size=12)

    k = len(ssums)
    space_between_names = 0.24

    # Draw technique names and lines
    for i in range(math.ceil(k / 2)):
        chei = cline + minnotsignificant + i * space_between_names
        line([(rankpos(ssums[i]), cline),
              (rankpos(ssums[i]), chei),
              (textspace - 0.1, chei)],
             linewidth=linewidth)
        if labels:
            text(textspace + 0.3, chei - 0.075, f"{ssums[i]:.3f}", ha="right", va="center", size=10)
        text(textspace - 0.2, chei, nnames[i], ha="right", va="center", size=14)

    for i in range(math.ceil(k / 2), k):
        chei = cline + minnotsignificant + (k - i - 1) * space_between_names
        line([(rankpos(ssums[i]), cline),
              (rankpos(ssums[i]), chei),
              (textspace + scalewidth + 0.1, chei)],
             linewidth=linewidth)
        if labels:
            text(textspace + scalewidth - 0.3, chei - 0.075, f"{ssums[i]:.3f}", ha="left", va="center", size=10)
        text(textspace + scalewidth + 0.2, chei, nnames[i],
             ha="left", va="center", size=14)

    # Draw significance lines
    start = cline + 0.2
    side = -0.02
    height = 0.1

    # Get the cliques
    cliques = form_cliques(p_values, nnames)
    achieved_half = False

    for clq in cliques:
        if len(clq) == 1:
            continue
        min_idx = np.array(clq).min()
        max_idx = np.array(clq).max()
        if min_idx >= len(nnames) / 2 and achieved_half == False:
            start = cline + 0.25
            achieved_half = True
        line([(rankpos(ssums[min_idx]) - side, start),
              (rankpos(ssums[max_idx]) + side, start)],
             linewidth=linewidth_sign)
        start += height


def form_cliques(p_values, nnames):
    """Form cliques of statistically similar techniques."""
    m = len(nnames)
    g_data = np.zeros((m, m), dtype=np.int64)

    for p in p_values:
        if p[3] == False:  # Not significantly different
            i = np.where(nnames == p[0])[0][0]
            j = np.where(nnames == p[1])[0][0]
            min_i = min(i, j)
            max_j = max(i, j)
            g_data[min_i, max_j] = 1

    g = networkx.Graph(g_data)
    return networkx.find_cliques(g)


def comprehensive_analysis(results=None, file_pattern=None, column_name='Plan Success',
                           alpha=0.05, title=None, labels=True, width=9,
                           output_prefix='analysis'):
    """
    Perform comprehensive analysis including CD diagram and LaTeX tables.

    Args:
        results: Pre-loaded dictionary of results (technique_name -> binary array)
        file_pattern: Pattern to match CSV files (if results not provided)
        column_name: Name of the column containing binary results
        alpha: Significance level
        title: Title for the diagram
        labels: Whether to show success rate labels
        width: Width of the figure
        output_prefix: Prefix for output files
    """
    # Load results if not provided
    if results is None:
        results = load_technique_results(file_pattern or '*.csv', column_name)

    # Perform McNemar tests with Holm correction
    p_values, success_rates = mcnemar_holm_correction(results, alpha)

    # Sort techniques by success rate (descending)
    sorted_techniques = sorted(success_rates.items(), key=lambda x: x[1], reverse=True)
    technique_names = np.array([t[0] for t in sorted_techniques])
    technique_scores = np.array([t[1] for t in sorted_techniques])

    print("Success rates:")
    for name, rate in sorted_techniques:
        print(f"{name}: {rate:.3f}")

    print(f"\nSignificant differences (p < {alpha}):")
    for p in p_values:
        if p[3]:  # Significant
            print(f"{p[0]} vs {p[1]}: p = {p[2]:.3f} *")

    # Draw the CD diagram
    graph_ranks(technique_scores, technique_names, p_values,
                cd=None, reverse=True, width=width, textspace=1.5, labels=labels)

    font = {'family': 'sans-serif',
            'color': 'black',
            'weight': 'normal',
            'size': 18}

    if title:
        plt.title(title, fontdict=font, y=0.95, x=0.5)

    # Add x-axis label
    plt.text(0.5, 0.02, 'Success Rate', transform=plt.gca().transAxes,
             ha='center', va='bottom', fontsize=14)

    plt.savefig(f'{output_prefix}_cd_diagram.pdf', bbox_inches='tight', dpi=300)
    plt.close()

    # Generate LaTeX tables
    success_rates_latex = generate_latex_success_rates_table(success_rates)
    if column_name == 'Overall Status':
        table_type = "Overall Status"
    elif column_name == 'Plan Success':
        table_type = "Technical Validation Success"
    pairwise_latex = generate_latex_pairwise_table(p_values, success_rates, alpha, table_type)
    contingency_latex = generate_latex_contingency_tables(p_values, table_type)

    # Save LaTeX files
    with open(f'{output_prefix}_success_rates.tex', 'w') as f:
        f.write(success_rates_latex)

    with open(f'{output_prefix}_pairwise.tex', 'w') as f:
        f.write(pairwise_latex)

    with open(f'{output_prefix}_contingency_tables.tex', 'w') as f:
        f.write(contingency_latex)

    print(f"\nFiles generated:")
    print(f"- CD Diagram: {output_prefix}_cd_diagram.pdf")
    print(f"- Success Rates Table: {output_prefix}_success_rates.tex")
    print(f"- Pairwise Comparison Table: {output_prefix}_pairwise.tex")
    print(f"- Contingency Tables: {output_prefix}_contingency_tables.tex")


# Example usage for both column types
if __name__ == "__main__":
    # Analysis for Overall Status
    print("=== Analysis for Overall Status ===")
    comprehensive_analysis(
        file_pattern='*.csv',
        column_name='Overall Status',
        title='Critical Difference Diagram - Overall Status',
        alpha=0.05,
        labels=True,
        width=10,
        output_prefix='overall_status'
    )

    print("\n" + "=" * 50 + "\n")

    # Analysis for Plan Success
    print("=== Analysis for Plan Success ===")
    comprehensive_analysis(
        file_pattern='*.csv',
        column_name='Plan Success',
        title='Critical Difference Diagram - Plan Success',
        alpha=0.05,
        labels=True,
        width=10,
        output_prefix='plan_success'
    )