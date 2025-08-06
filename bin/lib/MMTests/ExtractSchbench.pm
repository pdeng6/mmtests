# ExtractSchbench.pm
package MMTests::ExtractSchbench;
use MMTests::SummariseSingleops;
use MMTests::Stat;
our @ISA = qw(MMTests::SummariseSingleops);

use strict;

sub initialise() {
	my ($self, $subHeading) = @_;
	$self->{_ModuleName} = "ExtractSchbench";
	$self->{_PlotYaxis}  = DataTypes::LABEL_TIME_USECONDS;
	$self->{_PlotXaxis}  = "Threads";
	$self->{_Opname} = "Lat";
	$self->{_FieldLength} = 12;
	$self->{_ExactSubheading} = 1;
	$self->{_ExactPlottype} = "simple";
	$self->{_DefaultPlot} = "1";
	$self->SUPER::initialise($subHeading);
}

sub extractReport() {
	my ($self, $reportDir) = @_;
	my @ratioops;

	my @groups = $self->discover_scaling_parameters($reportDir, "schbench-", ".log");
	foreach my $group (@groups) {
		open(INPUT, "$reportDir/schbench-$group.log") || die("Failed to open $group\n");
		my $metric = "";
		my %results = ();
		while (<INPUT>) {
			if ($_ =~ /^Wakeup Latencies percentiles/) {
				$metric = "wakeup";
				next;
			} elsif ($_ =~ /^Request Latencies percentiles/) {
				$metric = "request";
				next;
			} elsif ($_ =~ /^RPS percentiles/) {
				$metric = "rps";
				next;
			}

			if ($_ =~ /\*[ \t]+([0-9]+\.[0-9]+)th: ([0-9]+)/) {
				my $quartile = $1;
				my $lat = $2;
				$quartile =~ s/00$//;
				$results{"$metric-${quartile}th-qrtle-$group"} = $lat;
				if ($quartile == 99) {
					push @ratioops, "${quartile}th-qrtle-$group";
				}
			}
		}
		if (!%results) {
			printWarning("No results found in $reportDir/schbench-$group.log");
			next;
		} else {
			for my $key (keys %results) {
				$self->addData($key, 0, $results{$key});
			}
		}
		close INPUT;
	}

	$self->{_RatioOperations} = \@ratioops;
}
